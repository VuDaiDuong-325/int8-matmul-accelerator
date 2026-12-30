`timescale 1ns / 1ps
`default_nettype none
//==============================================================================
// Module   : gemv_engine_64mac  (Level 2 - Option 2B)
// Project  : INT8 GEMM/GEMV Accelerator - KR260 / Qwen2-Audio
//
// 64-Lane K-Stationary Streaming GEMV Engine cho LLM Decode (M = 1):
//   Y[1 x N] = A[1 x K] * B[K x N]  (INT8 x INT8 -> INT32)
//
// Kien truc:
//   - A_buf (2x BRAM36, 512 x 128-bit = 8192 byte): nap 1 lan qua kenh A (HPC0).
//   - 4 kenh MM2S B0..B3 (HP0..HP3, 4 x 128-bit = 512-bit/chu ky = 12.8 GB/s @200MHz)
//     qua 4 FWFT sync FIFO (512 x 128-bit) khu lech pha DDR giua 4 cong HP.
//   - 64 bo nhan-cong DSP48E2 (3 tang pipeline A/B_REG -> M_REG -> P_REG)
//     tich luy tron ven chieu K (1..8192) ngay trong DSP P_REG:
//       * 0 truy cap GBUF_B, 0 truy cap C_ACCUM, 0 chia k_dim, 0 WAIT_SER.
//   - Ngo ra 16-lane INT32 (512-bit) chuan AXI-Stream cap thang cho bo
//     int32_int8_requant_pc + sat_flag + S2MM dung chung voi loi 16x16.
//
// Bo tri ma tran B trong DDR (4-Port Vertical-Strip, boi 16 byte):
//   N64 = ceil(N / 64). Voi moi nhom ng = 0..N64-1 va cong p in {0,1,2,3}:
//     Cong p luu lien tuc K beat (16 byte/beat = cot [64*ng + 16*p .. +15]),
//     cac cot >= N pad 0. Tong moi cong = N64 * K * 16 byte.
//     Tu dong chia lenh MM2S <= 4 MB (< 8 MB gioi han 23-bit BTT).
//==============================================================================

module gemv_engine_64mac #(
    parameter ADDR_W        = 32,
    parameter DIM_W         = 20,
    parameter K_MAX         = 8192,
    parameter BFIFO_DEPTH   = 512,
    parameter MAX_CMD_BYTES = 4194304   // 4 MB = 262,144 beats (< 23-bit BTT max)
)(
    input  wire                  CLK_i,
    input  wire                  RST_i,          // active-low synchronous reset

    // Cau hinh & dieu khien
    input  wire                  start_i,
    input  wire [DIM_W-1:0]      cfg_n_total_i,
    input  wire [DIM_W-1:0]      cfg_k_total_i,
    input  wire [ADDR_W-1:0]     cfg_base_a_i,
    input  wire [ADDR_W-1:0]     cfg_base_b0_i,
    input  wire [ADDR_W-1:0]     cfg_base_b1_i,
    input  wire [ADDR_W-1:0]     cfg_base_b2_i,
    input  wire [ADDR_W-1:0]     cfg_base_b3_i,

    output reg                   busy_o,
    output reg                   done_o,
    output reg                   err_o,
    output wire                  a_loaded_o,

    // Hardware Performance Counters (chu ky @ CLK_i)
    output reg  [31:0]           perf_cyc_busy_o,
    output reg  [31:0]           perf_cyc_fetch_b_o,
    output reg  [31:0]           perf_cyc_wait_b_o,
    output reg  [31:0]           perf_cyc_drain_o,
    output reg  [31:0]           perf_cyc_core_run_o,

    // Kenh MM2S A (dung chung DataMover AC / HPC0)
    output reg  [71:0]           a_cmd_tdata,
    output reg                   a_cmd_tvalid,
    input  wire                  a_cmd_tready,
    input  wire [127:0]          a_tdata,
    input  wire                  a_tvalid,
    output wire                  a_tready,
    input  wire                  a_tlast,

    // 4 Kenh MM2S B0..B3 (HP0..HP3 MM2S-only)
    output reg  [71:0]           b0_cmd_tdata,
    output reg                   b0_cmd_tvalid,
    input  wire                  b0_cmd_tready,
    input  wire [127:0]          b0_tdata,
    input  wire                  b0_tvalid,
    output wire                  b0_tready,
    input  wire                  b0_tlast,

    output reg  [71:0]           b1_cmd_tdata,
    output reg                   b1_cmd_tvalid,
    input  wire                  b1_cmd_tready,
    input  wire [127:0]          b1_tdata,
    input  wire                  b1_tvalid,
    output wire                  b1_tready,
    input  wire                  b1_tlast,

    output reg  [71:0]           b2_cmd_tdata,
    output reg                   b2_cmd_tvalid,
    input  wire                  b2_cmd_tready,
    input  wire [127:0]          b2_tdata,
    input  wire                  b2_tvalid,
    output wire                  b2_tready,
    input  wire                  b2_tlast,

    output reg  [71:0]           b3_cmd_tdata,
    output reg                   b3_cmd_tvalid,
    input  wire                  b3_cmd_tready,
    input  wire [127:0]          b3_tdata,
    input  wire                  b3_tvalid,
    output wire                  b3_tready,
    input  wire                  b3_tlast,

    // Ngo ra 16-lane INT32 (512-bit) -> shared requant / S2MM
    output wire [511:0]          m_axis_c32_tdata,
    output wire                  m_axis_c32_tvalid,
    input  wire                  m_axis_c32_tready,
    output wire                  m_axis_c32_tlast,
    output wire [15:0]           m_axis_c32_ntile_o
);

    // =========================================================================
    // TRANG THAI & KIEM TRA CAU HINH
    // =========================================================================
    localparam [2:0] S_IDLE   = 3'd0,
                     S_INIT   = 3'd1,
                     S_LOAD_A = 3'd2,
                     S_RUN    = 3'd3,
                     S_FLUSH  = 3'd4,
                     S_INIT2  = 3'd5;

    reg [2:0] state_r;

    wire cfg_ok_w = (cfg_n_total_i != 0) &&
                    (cfg_k_total_i != 0) && (cfg_k_total_i <= K_MAX) &&
                    (cfg_base_a_i[3:0]  == 4'd0) &&
                    (cfg_base_b0_i[3:0] == 4'd0) &&
                    (cfg_base_b1_i[3:0] == 4'd0) &&
                    (cfg_base_b2_i[3:0] == 4'd0) &&
                    (cfg_base_b3_i[3:0] == 4'd0);

    function automatic [71:0] mk_cmd;
        input [ADDR_W-1:0] addr;
        input [22:0]       btt;
        begin
            // RSVD[71:68]=0, TAG[67:64]=0, SADDR[63:32], DRR=0, EOF=1, DSA=0, TYPE=1(INCR), BTT[22:0]
            mk_cmd = {4'b0, 4'b0, addr, 1'b0, 1'b1, 6'b0, 1'b1, btt};
        end
    endfunction

    // Thanh ghi cau hinh chot luc start_i (tranh critical path)
    reg [15:0] n64_r;            // ceil(N / 64), 1..16384
    reg [15:0] ntiles_r;         // ceil(N / 16), 1..65536 (dung 17-bit ben duoi)
    reg [16:0] ntiles_m1_r;      // ceil(N / 16) - 1
    reg [13:0] k_r;              // 1..8192
    reg [13:0] k_m1_r;           // K - 1
    reg [8:0]  a_beats_m1_r;     // ceil(K / 16) - 1 (0..511)
    reg [13:0] a_btt_r;          // ceil(K / 16) * 16 (16..8192)
    reg [ADDR_W-1:0] base_a_r;

    // =========================================================================
    // BO DEM A_BUF (512 x 128-bit = 8192 byte = 2 BRAM36)
    // =========================================================================
    reg  [8:0]   a_wr_cnt_r;
    reg          a_cmd_sent_r;
    reg          a_loaded_r;
    assign       a_loaded_o = a_loaded_r;
    wire         a_we_w = (state_r == S_LOAD_A) && a_tvalid && !a_loaded_r;
    assign       a_tready = (state_r == S_LOAD_A) && !a_loaded_r;

    reg  [13:0]  k_cnt_r;
    reg  [15:0]  ng_cnt_r;
    wire [127:0] a_word_s1_w;
    wire         b_fire_w;

    xpm_memory_sdpram #(
        .ADDR_WIDTH_A(9), .ADDR_WIDTH_B(9),
        .WRITE_DATA_WIDTH_A(128), .READ_DATA_WIDTH_B(128),
        .MEMORY_SIZE(128 * 512), .READ_LATENCY_B(1), .MEMORY_PRIMITIVE("block"),
        .WRITE_MODE_B("read_first")
    ) u_abuf (
        .clka(CLK_i), .clkb(CLK_i), .ena(1'b1),
        .enb(b_fire_w),
        .wea(a_we_w), .addra(a_wr_cnt_r), .dina(a_tdata),
        .addrb(k_cnt_r[12:4]), .doutb(a_word_s1_w),
        .rstb(1'b0), .sleep(1'b0), .regceb(1'b1),
        .injectsbiterra(1'b0), .injectdbiterra(1'b0)
    );

    // =========================================================================
    // 4 KENH PHAT LENH MM2S B0..B3 (TU DONG CHIA <= 4 MB) + 4 SYNC FWFT FIFO
    // =========================================================================
    reg [ADDR_W-1:0] b_addr_r [0:3];
    reg [31:0]       b_rem_r  [0:3];   // so byte con lai can phat lenh cho cong p
    reg              b_cmd_act_r [0:3];

    wire [127:0] bfifo_dout [0:3];
    wire         bfifo_full [0:3];
    wire         bfifo_empty[0:3];

    assign b0_tready = !bfifo_full[0];
    assign b1_tready = !bfifo_full[1];
    assign b2_tready = !bfifo_full[2];
    assign b3_tready = !bfifo_full[3];

    sc_fifo_fwft #(.DATA_WIDTH(128), .DEPTH(BFIFO_DEPTH), .MEMORY_TYPE("block")) u_bfifo0 (
        .CLK_i(CLK_i), .RST_i(RST_i),
        .wr_en_i(b0_tvalid && b0_tready), .din_i(b0_tdata), .full_o(bfifo_full[0]),
        .rd_en_i(b_fire_w), .dout_o(bfifo_dout[0]), .empty_o(bfifo_empty[0])
    );
    sc_fifo_fwft #(.DATA_WIDTH(128), .DEPTH(BFIFO_DEPTH), .MEMORY_TYPE("block")) u_bfifo1 (
        .CLK_i(CLK_i), .RST_i(RST_i),
        .wr_en_i(b1_tvalid && b1_tready), .din_i(b1_tdata), .full_o(bfifo_full[1]),
        .rd_en_i(b_fire_w), .dout_o(bfifo_dout[1]), .empty_o(bfifo_empty[1])
    );
    sc_fifo_fwft #(.DATA_WIDTH(128), .DEPTH(BFIFO_DEPTH), .MEMORY_TYPE("block")) u_bfifo2 (
        .CLK_i(CLK_i), .RST_i(RST_i),
        .wr_en_i(b2_tvalid && b2_tready), .din_i(b2_tdata), .full_o(bfifo_full[2]),
        .rd_en_i(b_fire_w), .dout_o(bfifo_dout[2]), .empty_o(bfifo_empty[2])
    );
    sc_fifo_fwft #(.DATA_WIDTH(128), .DEPTH(BFIFO_DEPTH), .MEMORY_TYPE("block")) u_bfifo3 (
        .CLK_i(CLK_i), .RST_i(RST_i),
        .wr_en_i(b3_tvalid && b3_tready), .din_i(b3_tdata), .full_o(bfifo_full[3]),
        .rd_en_i(b_fire_w), .dout_o(bfifo_dout[3]), .empty_o(bfifo_empty[3])
    );

    wire b_all_valid_w = !bfifo_empty[0] && !bfifo_empty[1] && !bfifo_empty[2] && !bfifo_empty[3];

    // =========================================================================
    // 64-LANE PIPELINE (S1: A_BUF + B_REG -> S2: DSP A/B -> S3: DSP M -> S4: DSP P)
    // =========================================================================
    reg          v_s1_r, k_first_s1_r, k_last_s1_r;
    reg  [3:0]   k_byte_s1_r;
    reg  [511:0] b_s1_r;

    reg          v_s2_r, k_first_s2_r, k_last_s2_r;
    reg          v_s3_r, k_first_s3_r, k_last_s3_r;
    reg          cap_s4_r;

    // Drain shadow buffer: 64 INT32 ket qua cua nhom ng vua xong
    reg  signed [31:0] drain_buf_r [0:63];
    reg                drain_valid_r;
    reg  [1:0]         drain_chunk_r;
    reg  [16:0]        out_ntile_r;

    // Chinh sach stall an toan tuyet doi cho ca K = 1..7, va 0 stall khi K >= 8
    wire inflight_last_w = (v_s1_r && k_last_s1_r) ||
                           (v_s2_r && k_last_s2_r) ||
                           (v_s3_r && k_last_s3_r) ||
                           cap_s4_r || drain_valid_r;
    wire out_stall_w = (k_cnt_r == k_m1_r) && inflight_last_w;

    assign b_fire_w = (state_r == S_RUN) && b_all_valid_w && !out_stall_w;

    // Chon byte A[k] tu a_word_s1_w (sau 1 chu ky doc u_abuf)
    wire signed [7:0] a_byte_s1_w = $signed(a_word_s1_w[k_byte_s1_r*8 +: 8]);

    // Level 3A (W5 + P5): 64 DSP48E2 MAC lanes — DUNG 1 DSP/lane (AREG+BREG+MREG+PREG, khong reset datapath)
    genvar j;
    generate
        for (j = 0; j < 64; j = j + 1) begin : MAC64
            wire signed [31:0] acc_w;
            gemv_mac_lane u_mac_lane (
                .CLK_i       (CLK_i),
                .v_s1_i      (v_s1_r),
                .v_s2_i      (v_s2_r),
                .v_s3_i      (v_s3_r),
                .k_first_s3_i(k_first_s3_r),
                .a_i         (a_byte_s1_w),
                .b_i         ($signed(b_s1_r[j*8 +: 8])),
                .acc_o       (acc_w)
            );

            always @(posedge CLK_i) begin
                if (cap_s4_r) begin
                    drain_buf_r[j] <= acc_w;
                end
            end
        end
    endgenerate

    // =========================================================================
    // NGO RA 16-LANE AXI-STREAM (512-BIT)
    // =========================================================================
    wire [511:0] chunk_data_w [0:3];
    genvar ck, ln;
    generate
        for (ck = 0; ck < 4; ck = ck + 1) begin : OUT_CK
            for (ln = 0; ln < 16; ln = ln + 1) begin : OUT_LN
                assign chunk_data_w[ck][ln*32 +: 32] = drain_buf_r[ck*16 + ln];
            end
        end
    endgenerate

    wire is_last_ntile_w = (out_ntile_r == ntiles_m1_r);

    assign m_axis_c32_tdata   = chunk_data_w[drain_chunk_r];
    assign m_axis_c32_tvalid  = drain_valid_r;
    assign m_axis_c32_tlast   = is_last_ntile_w;
    assign m_axis_c32_ntile_o = out_ntile_r[15:0];

    // Thanh ghi PREG cho phep nhan n64_r * k_r (khong reset de Vivado hut tron vao DSP48E2 PREG, xoa DPOP-3)
    (* use_dsp = "yes" *) reg [29:0] init_b_beats_r = 30'd0;

    // Tinh kich thuoc lenh MM2S cho tung cong B (<= MAX_CMD_BYTES)
    wire [22:0] b0_btt_w = (b_rem_r[0] > MAX_CMD_BYTES) ? MAX_CMD_BYTES[22:0] : b_rem_r[0][22:0];
    wire [22:0] b1_btt_w = (b_rem_r[1] > MAX_CMD_BYTES) ? MAX_CMD_BYTES[22:0] : b_rem_r[1][22:0];
    wire [22:0] b2_btt_w = (b_rem_r[2] > MAX_CMD_BYTES) ? MAX_CMD_BYTES[22:0] : b_rem_r[2][22:0];
    wire [22:0] b3_btt_w = (b_rem_r[3] > MAX_CMD_BYTES) ? MAX_CMD_BYTES[22:0] : b_rem_r[3][22:0];

    // =========================================================================
    // FSM CHINH + PHAT LENH DMA + DRAIN + PERF COUNTERS
    // =========================================================================
    integer p;
    wire [DIM_W:0] n_plus63_w = {1'b0, cfg_n_total_i} + {{(DIM_W-5){1'b0}}, 6'd63};
    wire [DIM_W:0] n_plus15_w = {1'b0, cfg_n_total_i} + {{(DIM_W-3){1'b0}}, 4'd15};
    wire [14:0]    k_plus15_w = {1'b0, cfg_k_total_i[13:0]} + 15'd15;

    always @(posedge CLK_i) begin
        if (!RST_i) begin
            state_r       <= S_IDLE;
            busy_o        <= 1'b0;
            done_o        <= 1'b0;
            err_o         <= 1'b0;
            a_cmd_tvalid  <= 1'b0;
            a_cmd_tdata   <= 72'd0;
            b0_cmd_tvalid <= 1'b0; b0_cmd_tdata <= 72'd0;
            b1_cmd_tvalid <= 1'b0; b1_cmd_tdata <= 72'd0;
            b2_cmd_tvalid <= 1'b0; b2_cmd_tdata <= 72'd0;
            b3_cmd_tvalid <= 1'b0; b3_cmd_tdata <= 72'd0;
            a_wr_cnt_r    <= 9'd0;
            a_cmd_sent_r  <= 1'b0;
            a_loaded_r    <= 1'b0;
            k_cnt_r       <= 14'd0;
            ng_cnt_r      <= 16'd0;
            v_s1_r        <= 1'b0; k_first_s1_r <= 1'b0; k_last_s1_r <= 1'b0; k_byte_s1_r <= 4'd0; b_s1_r <= 512'd0;
            v_s2_r        <= 1'b0; k_first_s2_r <= 1'b0; k_last_s2_r <= 1'b0;
            v_s3_r        <= 1'b0; k_first_s3_r <= 1'b0; k_last_s3_r <= 1'b0;
            cap_s4_r      <= 1'b0;
            drain_valid_r <= 1'b0;
            drain_chunk_r <= 2'd0;
            out_ntile_r   <= 17'd0;
            for (p = 0; p < 4; p = p + 1) begin
                b_addr_r[p]    <= {ADDR_W{1'b0}};
                b_rem_r[p]     <= 32'd0;
                b_cmd_act_r[p] <= 1'b0;
            end
            perf_cyc_busy_o     <= 32'd0;
            perf_cyc_fetch_b_o  <= 32'd0;
            perf_cyc_wait_b_o   <= 32'd0;
            perf_cyc_drain_o    <= 32'd0;
            perf_cyc_core_run_o <= 32'd0;
        end else begin
            done_o <= 1'b0;

            // ---- Dich pipeline MAC 64-lane ----
            v_s1_r <= b_fire_w;
            if (b_fire_w) begin
                b_s1_r       <= {bfifo_dout[3], bfifo_dout[2], bfifo_dout[1], bfifo_dout[0]};
                k_byte_s1_r  <= k_cnt_r[3:0];
                k_first_s1_r <= (k_cnt_r == 14'd0);
                k_last_s1_r  <= (k_cnt_r == k_m1_r);
            end

            v_s2_r <= v_s1_r;
            if (v_s1_r) begin
                k_first_s2_r <= k_first_s1_r;
                k_last_s2_r  <= k_last_s1_r;
            end

            v_s3_r <= v_s2_r;
            if (v_s2_r) begin
                k_first_s3_r <= k_first_s2_r;
                k_last_s3_r  <= k_last_s2_r;
            end

            cap_s4_r <= v_s3_r && k_last_s3_r;

            // ---- Quan ly drain_buf_r -> m_axis_c32 ----
            if (cap_s4_r) begin
                drain_valid_r <= 1'b1;
                drain_chunk_r <= 2'd0;
            end else if (drain_valid_r && m_axis_c32_tready) begin
                out_ntile_r <= out_ntile_r + 17'd1;
                if (is_last_ntile_w) begin
                    drain_valid_r <= 1'b0;
                    busy_o        <= 1'b0;
                    done_o        <= 1'b1;
                    state_r       <= S_IDLE;
                end else if (drain_chunk_r == 2'd3) begin
                    drain_valid_r <= 1'b0;
                end else begin
                    drain_chunk_r <= drain_chunk_r + 2'd1;
                end
            end

            // ---- Bo phat lenh song song 4 cong B0..B3 (chay trong S_LOAD_A, S_RUN, S_FLUSH) ----
            if (state_r == S_LOAD_A || state_r == S_RUN || state_r == S_FLUSH) begin
                // Port 0
                if (b0_cmd_tvalid && b0_cmd_tready) begin
                    b0_cmd_tvalid <= 1'b0;
                end else if (!b0_cmd_tvalid && b_rem_r[0] != 32'd0) begin
                    b0_cmd_tvalid <= 1'b1;
                    b0_cmd_tdata  <= mk_cmd(b_addr_r[0], b0_btt_w);
                    b_addr_r[0]   <= b_addr_r[0] + {9'd0, b0_btt_w};
                    b_rem_r[0]    <= b_rem_r[0]  - {9'd0, b0_btt_w};
                end
                // Port 1
                if (b1_cmd_tvalid && b1_cmd_tready) begin
                    b1_cmd_tvalid <= 1'b0;
                end else if (!b1_cmd_tvalid && b_rem_r[1] != 32'd0) begin
                    b1_cmd_tvalid <= 1'b1;
                    b1_cmd_tdata  <= mk_cmd(b_addr_r[1], b1_btt_w);
                    b_addr_r[1]   <= b_addr_r[1] + {9'd0, b1_btt_w};
                    b_rem_r[1]    <= b_rem_r[1]  - {9'd0, b1_btt_w};
                end
                // Port 2
                if (b2_cmd_tvalid && b2_cmd_tready) begin
                    b2_cmd_tvalid <= 1'b0;
                end else if (!b2_cmd_tvalid && b_rem_r[2] != 32'd0) begin
                    b2_cmd_tvalid <= 1'b1;
                    b2_cmd_tdata  <= mk_cmd(b_addr_r[2], b2_btt_w);
                    b_addr_r[2]   <= b_addr_r[2] + {9'd0, b2_btt_w};
                    b_rem_r[2]    <= b_rem_r[2]  - {9'd0, b2_btt_w};
                end
                // Port 3
                if (b3_cmd_tvalid && b3_cmd_tready) begin
                    b3_cmd_tvalid <= 1'b0;
                end else if (!b3_cmd_tvalid && b_rem_r[3] != 32'd0) begin
                    b3_cmd_tvalid <= 1'b1;
                    b3_cmd_tdata  <= mk_cmd(b_addr_r[3], b3_btt_w);
                    b_addr_r[3]   <= b_addr_r[3] + {9'd0, b3_btt_w};
                    b_rem_r[3]    <= b_rem_r[3]  - {9'd0, b3_btt_w};
                end
            end

            // ---- FSM dieu khien chinh ----
            case (state_r)
                S_IDLE: begin
                    if (start_i) begin
                        // Level 3A (P6): tach cfg_ok_w khoi CE cua cac thanh ghi cau hinh/dia chi
                        n64_r        <= n_plus63_w[DIM_W:6];
                        ntiles_r     <= n_plus15_w[19:4];
                        ntiles_m1_r  <= n_plus15_w[DIM_W:4] - 17'd1;
                        k_r          <= cfg_k_total_i[13:0];
                        k_m1_r       <= cfg_k_total_i[13:0] - 14'd1;
                        a_beats_m1_r <= k_plus15_w[12:4] - 9'd1;
                        a_btt_r      <= {k_plus15_w[13:4], 4'b0000};
                        base_a_r     <= cfg_base_a_i;
                        if (!cfg_ok_w) begin
                            err_o <= 1'b1;
                        end else begin
                            err_o        <= 1'b0;
                            busy_o       <= 1'b1;
                            a_wr_cnt_r   <= 9'd0;
                            a_cmd_sent_r <= 1'b0;
                            a_loaded_r   <= 1'b0;
                            k_cnt_r      <= 14'd0;
                            ng_cnt_r     <= 16'd0;
                            out_ntile_r  <= 17'd0;
                            perf_cyc_busy_o     <= 32'd0;
                            perf_cyc_fetch_b_o  <= 32'd0;
                            perf_cyc_wait_b_o   <= 32'd0;
                            perf_cyc_drain_o    <= 32'd0;
                            perf_cyc_core_run_o <= 32'd0;
                            state_r      <= S_INIT;
                        end
                    end
                end

                S_INIT: begin
                    // Stage 1: phep nhan n64_r * k_r chot vao init_b_beats_r (DSP48E2 PREG) + nap b_addr_r
                    init_b_beats_r <= n64_r * k_r;
                    b_addr_r[0] <= cfg_base_b0_i;
                    b_addr_r[1] <= cfg_base_b1_i;
                    b_addr_r[2] <= cfg_base_b2_i;
                    b_addr_r[3] <= cfg_base_b3_i;
                    state_r <= S_INIT2;
                end

                S_INIT2: begin
                    // Stage 2: phan phoi tong so byte B/cong tu PREG sang 4 bo dem b_rem_r[0..3]
                    for (p = 0; p < 4; p = p + 1) begin
                        b_rem_r[p] <= {init_b_beats_r[27:0], 4'b0000};
                    end
                    state_r <= S_LOAD_A;
                end

                S_LOAD_A: begin
                    // Phat 1 lenh MM2S doc vector A[1xK], song song voi 4 cong B da bat dau prefetch
                    if (!a_cmd_sent_r && !a_cmd_tvalid) begin
                        a_cmd_tvalid <= 1'b1;
                        a_cmd_tdata  <= mk_cmd(base_a_r, {9'd0, a_btt_r});
                    end else if (a_cmd_tvalid && a_cmd_tready) begin
                        a_cmd_tvalid <= 1'b0;
                        a_cmd_sent_r <= 1'b1;
                    end

                    if (a_we_w) begin
                        if (a_wr_cnt_r == a_beats_m1_r) begin
                            a_loaded_r <= 1'b1;
                            state_r    <= S_RUN;
                        end else begin
                            a_wr_cnt_r <= a_wr_cnt_r + 9'd1;
                        end
                    end
                end

                S_RUN: begin
                    if (b_fire_w) begin
                        if (k_cnt_r == k_m1_r) begin
                            k_cnt_r <= 14'd0;
                            if (ng_cnt_r == n64_r - 16'd1) begin
                                state_r <= S_FLUSH;
                            end else begin
                                ng_cnt_r <= ng_cnt_r + 16'd1;
                            end
                        end else begin
                            k_cnt_r <= k_cnt_r + 14'd1;
                        end
                    end
                end

                S_FLUSH: begin
                    // Cho 4 tang pipeline + drain_buf_r xa not beat cuoi (done_o duoc dat o nhanh drain)
                end

                default: state_r <= S_IDLE;
            endcase

            // ---- Bo dem hieu nang phan cung (200 MHz) ----
            if (busy_o) begin
                perf_cyc_busy_o <= perf_cyc_busy_o + 32'd1;
                if ((b0_tvalid && b0_tready) || (b1_tvalid && b1_tready) ||
                    (b2_tvalid && b2_tready) || (b3_tvalid && b3_tready))
                    perf_cyc_fetch_b_o <= perf_cyc_fetch_b_o + 32'd1;
                if (state_r == S_RUN && !b_all_valid_w)
                    perf_cyc_wait_b_o <= perf_cyc_wait_b_o + 32'd1;
                if (v_s3_r)
                    perf_cyc_core_run_o <= perf_cyc_core_run_o + 32'd1;
                if (drain_valid_r || state_r == S_FLUSH)
                    perf_cyc_drain_o <= perf_cyc_drain_o + 32'd1;
            end
        end
    end

endmodule
`default_nettype wire
