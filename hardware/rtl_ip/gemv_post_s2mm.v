`timescale 1ns / 1ps
`default_nettype none
//==============================================================================
// Module   : gemv_post_s2mm  (Level 2 - Option 2B)
// Project  : INT8 GEMM/GEMV Accelerator - KR260 / Qwen2-Audio
//
// Xu ly hau ky cho nhanh gemv_engine_64mac (M = 1):
//   - Nhan luong 16-lane INT32 (512-bit) tu gemv_engine_64mac.
//   - Neu out_mode[0] == 1 (INT8): tu dong stream bang tham so PRAM (16 byte/kenh)
//     qua kenh mm2s_ac (sau khi A nap xong), dung chung bo int32_int8_requant_pc
//     (64 DSP) cua l2_tiling_agu -> tinh INT8 + sat_status + sat_row_mask[0].
//   - Ghi ket qua C8 (out_mode=01), C32 (out_mode=10), hoac ca hai (out_mode=11)
//     qua kenh S2MM (HPC0), tuan thu quy tac Command-Before-Data va cho du
//     s2mm_sts_tvalid moi phat done_o.
//==============================================================================

module gemv_post_s2mm #(
    parameter ADDR_W         = 32,
    parameter DIM_W          = 20,
    parameter PFIFO_DEPTH    = 512,
    parameter MAX_PARAM_BTT  = 4194304   // 4 MB / lenh MM2S PRAM
)(
    input  wire                  CLK_i,
    input  wire                  RST_i,

    input  wire                  start_i,
    input  wire                  a_loaded_i,       // 1 khi gemv_engine da nap xong A tren mm2s_ac
    input  wire [DIM_W-1:0]      cfg_n_total_i,
    input  wire [ADDR_W-1:0]     cfg_base_c_i,
    input  wire [ADDR_W-1:0]     cfg_base_c32_i,
    input  wire [ADDR_W-1:0]     cfg_base_param_i,
    input  wire [1:0]            cfg_out_mode_i,

    output reg                   busy_o,
    output reg                   done_o,
    output reg                   err_o,
    output wire [31:0]           sat_status_o,
    output reg  [255:0]          sat_row_mask_o,

    // Dau vao 16-lane INT32 tu gemv_engine_64mac
    input  wire [511:0]          s_c32_tdata,
    input  wire                  s_c32_tvalid,
    output wire                  s_c32_tready,
    input  wire                  s_c32_tlast,
    input  wire [15:0]           s_c32_ntile,

    // Kenh MM2S PRAM (chia se mm2s_ac sau khi a_loaded_i == 1)
    output reg  [71:0]           p_cmd_tdata,
    output reg                   p_cmd_tvalid,
    input  wire                  p_cmd_tready,
    input  wire [127:0]          p_tdata,
    input  wire                  p_tvalid,
    output wire                  p_tready,
    input  wire                  p_tlast,

    // Giao tiep dung chung int32_int8_requant_pc (do tre co dinh L = 7 chu ky)
    output reg                   rq_in_valid_o,
    output reg  [511:0]          rq_acc_o,
    output wire [511:0]          rq_bias_o,
    output wire [511:0]          rq_mult_o,
    output wire [127:0]          rq_shift_o,
    output wire [511:0]          rq_zp_o,
    input  wire                  rq_ovalid_i,
    input  wire [127:0]          rq_odata_i,
    input  wire [15:0]           rq_osat_i,

    // Kenh S2MM (HPC0)
    output reg  [71:0]           s2mm_cmd_tdata,
    output reg                   s2mm_cmd_tvalid,
    input  wire                  s2mm_cmd_tready,
    output reg  [127:0]          s2mm_tdata,
    output reg                   s2mm_tvalid,
    input  wire                  s2mm_tready,
    output reg                   s2mm_tlast,
    output reg  [15:0]           s2mm_tkeep,
    input  wire [7:0]            s2mm_sts_tdata,
    input  wire                  s2mm_sts_tvalid,
    output wire                  s2mm_sts_tready
);

    assign s2mm_sts_tready = 1'b1;

    function automatic [71:0] mk_cmd;
        input [ADDR_W-1:0] addr;
        input [22:0]       btt;
        begin
            mk_cmd = {4'b0, 4'b0, addr, 1'b0, 1'b1, 6'b0, 1'b1, btt};
        end
    endfunction

    function automatic [15:0] keep8;
        input [4:0] nt;
        begin
            keep8 = (nt == 5'd16) ? 16'hFFFF : ((16'h0001 << nt) - 16'h0001);
        end
    endfunction

    function automatic [15:0] keep32;
        input [4:0] nt;
        input [1:0] b;
        reg   [5:0] left;
        reg   [4:0] lanes;
        begin
            left   = {1'b0, nt} - {2'b00, b, 2'b00};
            lanes  = (left >= 6'd4) ? 5'd4 : left[4:0];
            keep32 = (lanes == 5'd4) ? 16'hFFFF : ((16'h0001 << (lanes << 2)) - 16'h0001);
        end
    endfunction

    function automatic [4:0] popcnt16;
        input [15:0] v;
        integer b;
        begin
            popcnt16 = 5'd0;
            for (b = 0; b < 16; b = b + 1) popcnt16 = popcnt16 + {4'd0, v[b]};
        end
    endfunction

    // Cau hinh chot luc start_i
    reg [DIM_W-1:0]  n_total_r;
    reg [16:0]       ntiles_m1_r;
    reg [ADDR_W-1:0] base_c_r, base_c32_r;
    reg              out_i8_r, out_i32_r;

    // =========================================================================
    // 1. PRAM STREAMING FIFO (chi hoat dong khi out_i8_r && a_loaded_i)
    // =========================================================================
    reg  [ADDR_W-1:0] p_addr_r;
    reg  [31:0]       p_rem_bytes_r;
    wire [22:0]       p_btt_w = (p_rem_bytes_r > MAX_PARAM_BTT) ? MAX_PARAM_BTT[22:0] : p_rem_bytes_r[22:0];

    wire [127:0] pfifo_dout_w;
    wire         pfifo_full_w, pfifo_empty_w;
    wire         pfifo_rd_w;
    assign       p_tready = busy_o && out_i8_r && a_loaded_i && !pfifo_full_w;

    sc_fifo_fwft #(.DATA_WIDTH(128), .DEPTH(PFIFO_DEPTH), .MEMORY_TYPE("block")) u_pfifo (
        .CLK_i(CLK_i), .RST_i(RST_i),
        .wr_en_i(p_tvalid && p_tready), .din_i(p_tdata), .full_o(pfifo_full_w),
        .rd_en_i(pfifo_rd_w), .dout_o(pfifo_dout_w), .empty_o(pfifo_empty_w)
    );

    // 16 kenh tham so requant tam thoi cho 1 tile 16 cot
    reg [31:0] p_bias_r  [0:15];
    reg [31:0] p_mult_r  [0:15];
    reg [7:0]  p_shift_r [0:15];
    reg [31:0] p_zp_r    [0:15];

    genvar gp;
    generate
        for (gp = 0; gp < 16; gp = gp + 1) begin : PACK_P
            assign rq_bias_o [gp*32 +: 32] = p_bias_r [gp];
            assign rq_mult_o [gp*32 +: 32] = p_mult_r [gp];
            assign rq_shift_o[gp*8  +: 8 ] = p_shift_r[gp];
            assign rq_zp_o   [gp*32 +: 32] = p_zp_r   [gp];
        end
    endgenerate

    // =========================================================================
    // 2. LUTRAM FIFO TRUNG GIAN GIUA PRODUCER (s_c32 + requant) VA S2MM WRITER
    // =========================================================================
    (* ram_style = "distributed" *) reg [511:0] raw_mem [0:15];
    (* ram_style = "distributed" *) reg [127:0] i8_mem  [0:15];
    (* ram_style = "distributed" *) reg [4:0]   nt_mem  [0:15];
    (* ram_style = "distributed" *) reg         last_mem[0:15];

    reg  [4:0] raw_wp_r, raw_rp_r, i8_wp_r, i8_rp_r, occ_r;
    wire [4:0] raw_cnt_w = raw_wp_r - raw_rp_r;
    wire [4:0] i8_cnt_w  = i8_wp_r  - i8_rp_r;
    wire       credit_ok_w = (occ_r < 5'd16);
    wire       wr_avail_w  = out_i8_r ? (i8_cnt_w != 5'd0) : (raw_cnt_w != 5'd0);

    // =========================================================================
    // 3. PRODUCER FSM: Nhan 1 tile s_c32 -> pop PRAM (neu INT8) -> day requant/raw_mem
    // =========================================================================
    localparam [1:0] PR_IDLE = 2'd0, PR_POP_P = 2'd1;
    reg [1:0]   pr_state_r;
    reg [511:0] pr_c32_r;
    reg [4:0]   pr_nt_r;
    reg         pr_last_r;
    reg [3:0]   pr_pidx_r;

    // Tinh so cot hop le nt = min(16, n_total - s_c32_ntile*16)
    wire [DIM_W:0] rem_n_in_w = {1'b0, n_total_r} - {1'b0, s_c32_ntile, 4'b0000};
    wire [4:0]     nt_in_w    = (rem_n_in_w >= 21'd16) ? 5'd16 : rem_n_in_w[4:0];

    assign s_c32_tready = busy_o && (pr_state_r == PR_IDLE) && credit_ok_w;
    assign pfifo_rd_w   = (pr_state_r == PR_POP_P) && !pfifo_empty_w;

    // Pipeline 8 tang mat na cot cho sat_flag (1 tang reg rq_in_valid_o + L=7 cua int32_int8_requant_pc)
    reg [15:0] rq_mask_r [0:7];
    reg        sat_any_r;
    reg [23:0] sat_cnt_r;
    assign sat_status_o = {sat_any_r, 7'd0, sat_cnt_r};

    wire [15:0] rq_eff_sat_w = rq_osat_i & rq_mask_r[7];
    wire [4:0]  rq_sat_pop_w = popcnt16(rq_eff_sat_w);
    wire [24:0] sat_cnt_next_w = {1'b0, sat_cnt_r} + {20'd0, rq_sat_pop_w};

    // =========================================================================
    // 4. S2MM WRITER FSM:
    //    - Che do single-stream (INT8-only hoac INT32-only): phat 1 lenh S2MM
    //      lon cho tung chunk <= 65536 cot (1 lenh duy nhat cho moi tang Qwen2!),
    //      stream du lieu lien tuc 1 beat/chu ky.
    //    - Che do Dual (out_mode=11): moi tile 16 cot phat 1 lenh INT8 + 1 lenh INT32.
    // =========================================================================
    localparam [3:0] W_IDLE     = 4'd0,
                     W_S_CMD    = 4'd1,   // single-stream: phat lenh S2MM chunk
                     W_S_DATA8  = 4'd2,   // single-stream INT8-only: stream beat
                     W_S_DATA32 = 4'd3,   // single-stream INT32-only: stream 1..4 beat/tile
                     W_D_WAIT   = 4'd4,   // dual-mode: cho tile san sang
                     W_D_CMD8   = 4'd5,
                     W_D_DAT8   = 4'd6,
                     W_D_CMD32  = 4'd7,
                     W_D_DAT32  = 4'd8,
                     W_WAIT_STS = 4'd9;

    reg [3:0]        w_state_r;
    reg [ADDR_W-1:0] w_addr8_r, w_addr32_r;
    reg [DIM_W-1:0]  w_rem_cols_r;       // so cot con lai cua single-stream
    reg [16:0]       w_chunk_tiles_r;    // so tile 16-cot trong chunk S2MM hien tai
    reg [16:0]       w_chunk_tcnt_r;     // bo dem tile trong chunk
    reg [1:0]        w_b32_r;            // beat 0..3 cua 1 tile INT32
    reg [511:0]      w_raw_r;
    reg [127:0]      w_i8_r;
    reg [4:0]        w_nt_r;
    reg              w_last_r;
    reg [31:0]       sts_exp_r, sts_rcv_r;

    // 65536 cot -> 64 KB (INT8) hoac 256 KB (INT32), luon < 23-bit BTT max (8 MB)
    wire [DIM_W-1:0] chunk_cols_w  = (w_rem_cols_r > 20'd65536) ? 20'd65536 : w_rem_cols_r;
    wire [16:0]      chunk_tiles_w = (chunk_cols_w + 20'd15) >> 4;
    wire [22:0]      chunk_btt_w   = out_i8_r ? {3'd0, chunk_cols_w} : {1'd0, chunk_cols_w, 2'b00};

    wire [4:0]       head_nt_w     = nt_mem[raw_rp_r[3:0]];
    wire [2:0]       head_nb32_w   = (head_nt_w + 5'd3) >> 2;
    wire [2:0]       w_nb32_w      = (w_nt_r + 5'd3) >> 2;

    wire pr_fire_w = (pr_state_r == PR_IDLE && s_c32_tvalid && s_c32_tready && !out_i8_r) ||
                     (pr_state_r == PR_POP_P && pfifo_rd_w && (pr_pidx_r == pr_nt_r[3:0] - 4'd1 || (pr_nt_r == 5'd16 && pr_pidx_r == 4'd15)));

    wire w_out_free_w = !s2mm_tvalid || s2mm_tready;
    wire w_pop_s8_w   = (w_state_r == W_S_DATA8) && wr_avail_w && w_out_free_w;
    wire w_pop_s32_w  = (w_state_r == W_S_DATA32) && wr_avail_w && w_out_free_w &&
                        ({1'b0, w_b32_r} == head_nb32_w - 3'd1);
    wire w_pop_dual_w = (w_state_r == W_D_WAIT) && wr_avail_w;
    wire w_pop_w      = w_pop_s8_w || w_pop_s32_w || w_pop_dual_w;

    integer k;
    wire [DIM_W:0] n_plus15_w = {1'b0, cfg_n_total_i} + {{(DIM_W-3){1'b0}}, 4'd15};

    always @(posedge CLK_i) begin
        if (!RST_i) begin
            busy_o          <= 1'b0;
            done_o          <= 1'b0;
            err_o           <= 1'b0;
            n_total_r       <= 0;
            ntiles_m1_r     <= 0;
            base_c_r        <= 0;
            base_c32_r      <= 0;
            out_i8_r        <= 1'b0;
            out_i32_r       <= 1'b0;
            p_cmd_tvalid    <= 1'b0;
            p_cmd_tdata     <= 72'd0;
            p_addr_r        <= 0;
            p_rem_bytes_r   <= 0;
            pr_state_r      <= PR_IDLE;
            pr_c32_r        <= 0;
            pr_nt_r         <= 0;
            pr_last_r       <= 0;
            pr_pidx_r       <= 0;
            rq_in_valid_o   <= 1'b0;
            rq_acc_o        <= 512'd0;
            for (k = 0; k < 8; k = k + 1) rq_mask_r[k] <= 16'd0;
            sat_any_r       <= 1'b0;
            sat_cnt_r       <= 24'd0;
            sat_row_mask_o  <= 256'd0;
            raw_wp_r        <= 0; raw_rp_r <= 0;
            i8_wp_r         <= 0; i8_rp_r  <= 0;
            occ_r           <= 0;
            w_state_r       <= W_IDLE;
            w_addr8_r       <= 0; w_addr32_r <= 0;
            w_rem_cols_r    <= 0;
            w_chunk_tiles_r <= 0; w_chunk_tcnt_r <= 0;
            w_b32_r         <= 0;
            w_raw_r         <= 0; w_i8_r <= 0; w_nt_r <= 0; w_last_r <= 0;
            s2mm_cmd_tvalid <= 1'b0; s2mm_cmd_tdata <= 72'd0;
            s2mm_tvalid     <= 1'b0; s2mm_tdata <= 128'd0; s2mm_tlast <= 1'b0; s2mm_tkeep <= 16'hFFFF;
            sts_exp_r       <= 0; sts_rcv_r <= 0;
        end else begin
            done_o        <= 1'b0;
            rq_in_valid_o <= 1'b0;

            // Dich pipeline mat na cot 8 tang cho requant
            for (k = 1; k < 8; k = k + 1) rq_mask_r[k] <= rq_mask_r[k-1];
            rq_mask_r[0] <= 16'd0;

            if (s2mm_tvalid && s2mm_tready) s2mm_tvalid <= 1'b0;
            if (s2mm_sts_tvalid) begin
                sts_rcv_r <= sts_rcv_r + 32'd1;
                if (s2mm_sts_tdata[6:4] != 3'b000) err_o <= 1'b1;
            end

            // Ghi ket qua requant vao i8_mem & cap nhat sat_flag
            if (busy_o && rq_ovalid_i) begin
                i8_mem[i8_wp_r[3:0]] <= rq_odata_i;
                i8_wp_r <= i8_wp_r + 5'd1;
                if (rq_eff_sat_w != 16'd0) begin
                    sat_any_r         <= 1'b1;
                    sat_cnt_r         <= sat_cnt_next_w[24] ? 24'hFFFFFF : sat_cnt_next_w[23:0];
                    sat_row_mask_o[0] <= 1'b1;
                end
            end

            // Credit FIFO
            occ_r <= occ_r + (pr_fire_w ? 5'd1 : 5'd0) - (w_pop_w ? 5'd1 : 5'd0);
            if (w_pop_w) begin
                raw_rp_r <= raw_rp_r + 5'd1;
                if (out_i8_r) i8_rp_r <= i8_rp_r + 5'd1;
            end

            // ---- Khoi dong job moi ----
            if (start_i && !busy_o) begin
                busy_o         <= 1'b1;
                err_o          <= 1'b0;
                n_total_r      <= cfg_n_total_i;
                ntiles_m1_r    <= n_plus15_w[DIM_W:4] - 17'd1;
                base_c_r       <= cfg_base_c_i;
                base_c32_r     <= cfg_base_c32_i;
                out_i8_r       <= cfg_out_mode_i[0];
                out_i32_r      <= cfg_out_mode_i[1];
                p_addr_r       <= cfg_base_param_i;
                p_rem_bytes_r  <= cfg_out_mode_i[0] ? {8'd0, cfg_n_total_i, 4'b0000} : 32'd0;
                p_cmd_tvalid   <= 1'b0;
                pr_state_r     <= PR_IDLE;
                sat_any_r      <= 1'b0;
                sat_cnt_r      <= 24'd0;
                sat_row_mask_o <= 256'd0;
                raw_wp_r       <= 0; raw_rp_r <= 0;
                i8_wp_r        <= 0; i8_rp_r  <= 0;
                occ_r          <= 0;
                w_addr8_r      <= cfg_base_c_i;
                w_addr32_r     <= cfg_base_c32_i;
                w_rem_cols_r   <= cfg_n_total_i;
                w_b32_r        <= 2'd0;
                sts_exp_r      <= 32'd0;
                sts_rcv_r      <= 32'd0;
                w_state_r      <= (cfg_out_mode_i == 2'b11) ? W_D_WAIT : W_S_CMD;
            end else if (busy_o) begin
                // ---- Phat lenh MM2S doc PRAM (sau khi A nap xong) ----
                if (out_i8_r && a_loaded_i) begin
                    if (p_cmd_tvalid && p_cmd_tready) begin
                        p_cmd_tvalid <= 1'b0;
                    end else if (!p_cmd_tvalid && p_rem_bytes_r != 32'd0) begin
                        p_cmd_tvalid  <= 1'b1;
                        p_cmd_tdata   <= mk_cmd(p_addr_r, p_btt_w);
                        p_addr_r      <= p_addr_r      + {9'd0, p_btt_w};
                        p_rem_bytes_r <= p_rem_bytes_r - {9'd0, p_btt_w};
                    end
                end

                // ---- Producer FSM ----
                case (pr_state_r)
                    PR_IDLE: begin
                        if (s_c32_tvalid && s_c32_tready) begin
                            if (!out_i8_r) begin
                                // INT32-only: ghi thang vao raw_mem
                                raw_mem [raw_wp_r[3:0]] <= s_c32_tdata;
                                nt_mem  [raw_wp_r[3:0]] <= nt_in_w;
                                last_mem[raw_wp_r[3:0]] <= s_c32_tlast;
                                raw_wp_r                <= raw_wp_r + 5'd1;
                            end else begin
                                // INT8 hoac Dual: pop nt_in_w muc PRAM tu u_pfifo
                                pr_c32_r   <= s_c32_tdata;
                                pr_nt_r    <= nt_in_w;
                                pr_last_r  <= s_c32_tlast;
                                pr_pidx_r  <= 4'd0;
                                pr_state_r <= PR_POP_P;
                            end
                        end
                    end

                    PR_POP_P: begin
                        if (pfifo_rd_w) begin
                            p_bias_r [pr_pidx_r] <= pfifo_dout_w[31:0];
                            p_mult_r [pr_pidx_r] <= pfifo_dout_w[63:32];
                            p_shift_r[pr_pidx_r] <= pfifo_dout_w[71:64];
                            p_zp_r   [pr_pidx_r] <= pfifo_dout_w[127:96];
                            if ({1'b0, pr_pidx_r} == pr_nt_r - 5'd1) begin
                                // Du tham so cho tat ca cot hop le -> day vao u_requant_pc + raw_mem
                                raw_mem [raw_wp_r[3:0]] <= pr_c32_r;
                                nt_mem  [raw_wp_r[3:0]] <= pr_nt_r;
                                last_mem[raw_wp_r[3:0]] <= pr_last_r;
                                raw_wp_r                <= raw_wp_r + 5'd1;
                                rq_in_valid_o           <= 1'b1;
                                rq_acc_o                <= pr_c32_r;
                                rq_mask_r[0]            <= keep8(pr_nt_r);
                                pr_state_r              <= PR_IDLE;
                            end else begin
                                pr_pidx_r <= pr_pidx_r + 4'd1;
                            end
                        end
                    end

                    default: pr_state_r <= PR_IDLE;
                endcase

                // ---- S2MM Writer FSM ----
                case (w_state_r)
                    // Single-stream (INT8-only hoac INT32-only): Command-Before-Data theo chunk <= 65536 cot
                    W_S_CMD: begin
                        if (!s2mm_cmd_tvalid) begin
                            s2mm_cmd_tvalid <= 1'b1;
                            s2mm_cmd_tdata  <= mk_cmd(out_i8_r ? w_addr8_r : w_addr32_r, chunk_btt_w);
                            w_chunk_tiles_r <= chunk_tiles_w;
                            w_chunk_tcnt_r  <= 17'd0;
                        end else if (s2mm_cmd_tready) begin
                            s2mm_cmd_tvalid <= 1'b0;
                            sts_exp_r       <= sts_exp_r + 32'd1;
                            w_addr8_r       <= w_addr8_r  + {12'd0, chunk_cols_w};
                            w_addr32_r      <= w_addr32_r + {10'd0, chunk_cols_w, 2'b00};
                            w_rem_cols_r    <= w_rem_cols_r - chunk_cols_w;
                            w_b32_r         <= 2'd0;
                            w_state_r       <= out_i8_r ? W_S_DATA8 : W_S_DATA32;
                        end
                    end

                    W_S_DATA8: begin
                        if (wr_avail_w && w_out_free_w) begin
                            s2mm_tdata  <= i8_mem[i8_rp_r[3:0]];
                            s2mm_tvalid <= 1'b1;
                            s2mm_tkeep  <= keep8(head_nt_w);
                            s2mm_tlast  <= (w_chunk_tcnt_r == w_chunk_tiles_r - 17'd1);
                            if (w_chunk_tcnt_r == w_chunk_tiles_r - 17'd1) begin
                                w_state_r <= (w_rem_cols_r == 0) ? W_WAIT_STS : W_S_CMD;
                            end else begin
                                w_chunk_tcnt_r <= w_chunk_tcnt_r + 17'd1;
                            end
                        end
                    end

                    W_S_DATA32: begin
                        if (wr_avail_w && w_out_free_w) begin
                            s2mm_tdata  <= raw_mem[raw_rp_r[3:0]][w_b32_r*128 +: 128];
                            s2mm_tvalid <= 1'b1;
                            s2mm_tkeep  <= keep32(head_nt_w, w_b32_r);
                            s2mm_tlast  <= (w_chunk_tcnt_r == w_chunk_tiles_r - 17'd1) &&
                                           ({1'b0, w_b32_r} == head_nb32_w - 3'd1);
                            if ({1'b0, w_b32_r} == head_nb32_w - 3'd1) begin
                                w_b32_r <= 2'd0;
                                if (w_chunk_tcnt_r == w_chunk_tiles_r - 17'd1) begin
                                    w_state_r <= (w_rem_cols_r == 0) ? W_WAIT_STS : W_S_CMD;
                                end else begin
                                    w_chunk_tcnt_r <= w_chunk_tcnt_r + 17'd1;
                                end
                            end else begin
                                w_b32_r <= w_b32_r + 2'd1;
                            end
                        end
                    end

                    // Dual mode (out_mode == 2'b11): moi tile ghi INT8 + INT32
                    W_D_WAIT: begin
                        if (wr_avail_w) begin
                            w_raw_r   <= raw_mem [raw_rp_r[3:0]];
                            w_i8_r    <= i8_mem  [i8_rp_r[3:0]];
                            w_nt_r    <= nt_mem  [raw_rp_r[3:0]];
                            w_last_r  <= last_mem[raw_rp_r[3:0]];
                            w_state_r <= W_D_CMD8;
                        end
                    end

                    W_D_CMD8: begin
                        if (!s2mm_cmd_tvalid) begin
                            s2mm_cmd_tvalid <= 1'b1;
                            s2mm_cmd_tdata  <= mk_cmd(w_addr8_r, {18'd0, w_nt_r});
                        end else if (s2mm_cmd_tready) begin
                            s2mm_cmd_tvalid <= 1'b0;
                            sts_exp_r       <= sts_exp_r + 32'd1;
                            w_addr8_r       <= w_addr8_r + {27'd0, w_nt_r};
                            w_state_r       <= W_D_DAT8;
                        end
                    end

                    W_D_DAT8: begin
                        if (w_out_free_w) begin
                            s2mm_tdata  <= w_i8_r;
                            s2mm_tvalid <= 1'b1;
                            s2mm_tkeep  <= keep8(w_nt_r);
                            s2mm_tlast  <= 1'b1;
                            w_state_r   <= W_D_CMD32;
                        end
                    end

                    W_D_CMD32: begin
                        if (!s2mm_cmd_tvalid) begin
                            s2mm_cmd_tvalid <= 1'b1;
                            s2mm_cmd_tdata  <= mk_cmd(w_addr32_r, {16'd0, w_nt_r, 2'b00});
                        end else if (s2mm_cmd_tready) begin
                            s2mm_cmd_tvalid <= 1'b0;
                            sts_exp_r       <= sts_exp_r + 32'd1;
                            w_addr32_r      <= w_addr32_r + {25'd0, w_nt_r, 2'b00};
                            w_b32_r         <= 2'd0;
                            w_state_r       <= W_D_DAT32;
                        end
                    end

                    W_D_DAT32: begin
                        if (w_out_free_w) begin
                            s2mm_tdata  <= w_raw_r[w_b32_r*128 +: 128];
                            s2mm_tvalid <= 1'b1;
                            s2mm_tkeep  <= keep32(w_nt_r, w_b32_r);
                            s2mm_tlast  <= ({1'b0, w_b32_r} == w_nb32_w - 3'd1);
                            if ({1'b0, w_b32_r} == w_nb32_w - 3'd1) begin
                                w_state_r <= w_last_r ? W_WAIT_STS : W_D_WAIT;
                            end else begin
                                w_b32_r <= w_b32_r + 2'd1;
                            end
                        end
                    end

                    // Cho tat ca beat S2MM roi di + du status S2MM moi bao done_o
                    W_WAIT_STS: begin
                        if (!s2mm_tvalid && (sts_rcv_r == sts_exp_r)) begin
                            busy_o    <= 1'b0;
                            done_o    <= 1'b1;
                            w_state_r <= W_IDLE;
                        end
                    end

                    default: w_state_r <= W_IDLE;
                endcase
            end
        end
    end

endmodule
`default_nettype wire
