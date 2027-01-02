`timescale 1ns / 1ps
`default_nettype none
//==============================================================================
// Module   : gemm_top_l2   (Level 2 - Option 2B, HW_VERSION = 0x0008_0001)
// Project  : INT8 GEMM/GEMV Accelerator - KR260 / Qwen2-Audio
//
// Hybrid Dual-Engine Top Wrapper:
//   1) cfg_gemv_mode_i == 0 : Chay loi 16x16 OS Systolic Array (u_l2_tiling_agu)
//      qua cong mm2s/s2mm (HPC0) — ho tro row-major, packed-B 64KB (Encoder),
//      va 4-port striped B0..B3 (Prefill / Speculative Verify, 0 extra CMA!).
//   2) cfg_gemv_mode_i == 1 : Chay nhanh 64-MAC Streaming GEMV (u_gemv_engine_64mac
//      + u_gemv_post_s2mm) cho LLM Decode (M = 1) qua 4 cong HP0..HP3 (mm2s_b0..b3)
//      + HPC0 (A, PRAM, S2MM C8/C32), dung chung bo int32_int8_requant_pc (64 DSP)
//      cua u_l2_tiling_agu -> giu tong DSP = 384 (30.8%) va 100% Bit-Exact!
//==============================================================================

module gemm_top_l2 #(
    parameter N          = 16,
    parameter M_BLK      = 256,
    parameter N_BLK      = 256,
    parameter K_BLK      = 256,
    parameter ADDR_W     = 32,
    parameter DIM_W      = 20,
    parameter FIFO_DEPTH = 1024,
    parameter BRAM_DEPTH = 1024
)(
    (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 CLK_i CLK" *)
    (* X_INTERFACE_PARAMETER = "ASSOCIATED_RESET RST_i, ASSOCIATED_BUSIF mm2s_cmd:mm2s:s2mm_cmd:s2mm:s2mm_sts:mm2s_b0_cmd:mm2s_b0:mm2s_b1_cmd:mm2s_b1:mm2s_b2_cmd:mm2s_b2:mm2s_b3_cmd:mm2s_b3:mm2s_sts:mm2s_b0_sts:mm2s_b1_sts:mm2s_b2_sts:mm2s_b3_sts" *)
    input  wire           CLK_i,
    (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 RST_i RST" *)
    input  wire           RST_i,

    input  wire [DIM_W-1:0]   cfg_m_total_i,
    input  wire [DIM_W-1:0]   cfg_n_total_i,
    input  wire [DIM_W-1:0]   cfg_k_total_i,
    input  wire [DIM_W-1:0]   cfg_k_dim_i,
    input  wire [ADDR_W-1:0]  cfg_base_a_i,
    input  wire [ADDR_W-1:0]  cfg_base_b_i,
    input  wire [ADDR_W-1:0]  cfg_base_b1_i,
    input  wire [ADDR_W-1:0]  cfg_base_b2_i,
    input  wire [ADDR_W-1:0]  cfg_base_b3_i,
    input  wire [ADDR_W-1:0]  cfg_base_c_i,
    input  wire [ADDR_W-1:0]  cfg_base_c32_i,
    input  wire [ADDR_W-1:0]  cfg_base_param_i,
    input  wire [ADDR_W-1:0]  cfg_lda_i,
    input  wire [ADDR_W-1:0]  cfg_ldb_i,
    input  wire [ADDR_W-1:0]  cfg_ldc_i,
    input  wire [ADDR_W-1:0]  cfg_ldc32_i,
    input  wire [1:0]         cfg_out_mode_i,
    input  wire               cfg_b_packed_i,
    input  wire               cfg_sat_sym_i,
    input  wire               cfg_gemv_mode_i,
    input  wire               cfg_b_striped_i,

    input  wire   start_i,
    output wire   busy_o,
    output wire   done_o,
    output wire   err_o,

    // Hardware Performance Counters & Saturation Status
    output wire [31:0]        perf_cyc_busy_o,
    output wire [31:0]        perf_cyc_fetch_b_o,
    output wire [31:0]        perf_cyc_wait_gbuf_o,
    output wire [31:0]        perf_cyc_drain_o,
    output wire [31:0]        perf_cyc_core_run_o,
    output wire [31:0]        sat_status_o,
    output wire [255:0]       sat_row_mask_o,

    // Kenh AC (HPC0: MM2S cho A/PRAM/B-16x16 + S2MM cho C8/C32)
    (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 mm2s_sts TDATA" *)
    input  wire [7:0]  mm2s_sts_tdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 mm2s_sts TVALID" *)
    input  wire        mm2s_sts_tvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 mm2s_sts TREADY" *)
    output wire        mm2s_sts_tready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 mm2s_b0_sts TDATA" *)
    input  wire [7:0]  mm2s_b0_sts_tdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 mm2s_b0_sts TVALID" *)
    input  wire        mm2s_b0_sts_tvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 mm2s_b0_sts TREADY" *)
    output wire        mm2s_b0_sts_tready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 mm2s_b1_sts TDATA" *)
    input  wire [7:0]  mm2s_b1_sts_tdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 mm2s_b1_sts TVALID" *)
    input  wire        mm2s_b1_sts_tvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 mm2s_b1_sts TREADY" *)
    output wire        mm2s_b1_sts_tready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 mm2s_b2_sts TDATA" *)
    input  wire [7:0]  mm2s_b2_sts_tdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 mm2s_b2_sts TVALID" *)
    input  wire        mm2s_b2_sts_tvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 mm2s_b2_sts TREADY" *)
    output wire        mm2s_b2_sts_tready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 mm2s_b3_sts TDATA" *)
    input  wire [7:0]  mm2s_b3_sts_tdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 mm2s_b3_sts TVALID" *)
    input  wire        mm2s_b3_sts_tvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:axis:1.0 mm2s_b3_sts TREADY" *)
    output wire        mm2s_b3_sts_tready,

    output wire [71:0]        mm2s_cmd_tdata,
    output wire               mm2s_cmd_tvalid,
    input  wire               mm2s_cmd_tready,
    input  wire [N*8-1:0]     mm2s_tdata,
    input  wire               mm2s_tvalid,
    output wire               mm2s_tready,
    input  wire               mm2s_tlast,

    output wire [71:0]        s2mm_cmd_tdata,
    output wire               s2mm_cmd_tvalid,
    input  wire               s2mm_cmd_tready,
    output wire [N*8-1:0]     s2mm_tdata,
    output wire               s2mm_tvalid,
    input  wire               s2mm_tready,
    output wire               s2mm_tlast,
    output wire [N-1:0]       s2mm_tkeep,
    input  wire [7:0]         s2mm_sts_tdata,
    input  wire               s2mm_sts_tvalid,
    output wire               s2mm_sts_tready,

    // Level 2: 4 Kenh MM2S-only doc trong so B song song (HP0..HP3)
    output wire [71:0]        mm2s_b0_cmd_tdata,
    output wire               mm2s_b0_cmd_tvalid,
    input  wire               mm2s_b0_cmd_tready,
    input  wire [N*8-1:0]     mm2s_b0_tdata,
    input  wire               mm2s_b0_tvalid,
    output wire               mm2s_b0_tready,
    input  wire               mm2s_b0_tlast,

    output wire [71:0]        mm2s_b1_cmd_tdata,
    output wire               mm2s_b1_cmd_tvalid,
    input  wire               mm2s_b1_cmd_tready,
    input  wire [N*8-1:0]     mm2s_b1_tdata,
    input  wire               mm2s_b1_tvalid,
    output wire               mm2s_b1_tready,
    input  wire               mm2s_b1_tlast,

    output wire [71:0]        mm2s_b2_cmd_tdata,
    output wire               mm2s_b2_cmd_tvalid,
    input  wire               mm2s_b2_cmd_tready,
    input  wire [N*8-1:0]     mm2s_b2_tdata,
    input  wire               mm2s_b2_tvalid,
    output wire               mm2s_b2_tready,
    input  wire               mm2s_b2_tlast,

    output wire [71:0]        mm2s_b3_cmd_tdata,
    output wire               mm2s_b3_cmd_tvalid,
    input  wire               mm2s_b3_cmd_tready,
    input  wire [N*8-1:0]     mm2s_b3_tdata,
    input  wire               mm2s_b3_tvalid,
    output wire               mm2s_b3_tready,
    input  wire               mm2s_b3_tlast
);

    // =========================================================================
    // TRONG TAI CHE DO (GEMM 16x16 vs GEMV 64-MAC)
    // =========================================================================
    reg gemv_active_r;       // 1 trong suot thoi gian job GEMV dang chay
    reg last_mode_gemv_r;    // giu mode cua job gan nhat de doc perf/sat/err sau done_o
    reg gemv_err_r;
    reg gemv_err_done_r;

    wire gemv_cfg_ok_w = (cfg_m_total_i == {{(DIM_W-1){1'b0}}, 1'b1}) &&
                         (cfg_n_total_i != 0) &&
                         (cfg_k_total_i != 0) && (cfg_k_total_i <= 20'd8192) &&
                         (cfg_out_mode_i != 2'b00) &&
                         (cfg_base_a_i[3:0]  == 4'd0) &&
                         (cfg_base_b_i[3:0]  == 4'd0) &&
                         (cfg_base_b1_i[3:0] == 4'd0) &&
                         (cfg_base_b2_i[3:0] == 4'd0) &&
                         (cfg_base_b3_i[3:0] == 4'd0) &&
                         (!cfg_out_mode_i[0] || ((cfg_base_c_i[3:0] == 4'd0) && (cfg_base_param_i[3:0] == 4'd0))) &&
                         (!cfg_out_mode_i[1] ||  (cfg_base_c32_i[3:0] == 4'd0));

    wire agu_busy_w, agu_done_w, agu_err_w;
    wire gemv_busy_w, gemv_done_w, gemv_err_w, gemv_a_loaded_w;
    wire post_busy_w, post_done_w, post_err_w;

    // Each accepted MM2S command produces exactly one status, independent of TLAST.
    // Never publish DONE (or accept another job) while read responses are pending.
    reg wait_read_status_r;
    wire any_busy_w = agu_busy_w || gemv_active_r || wait_read_status_r;
    wire start_gemm_w = start_i && !any_busy_w && !cfg_gemv_mode_i;
    wire start_gemv_w = start_i && !any_busy_w &&  cfg_gemv_mode_i && gemv_cfg_ok_w;

    always @(posedge CLK_i) begin
        if (!RST_i) begin
            gemv_active_r    <= 1'b0;
            last_mode_gemv_r <= 1'b0;
            gemv_err_r       <= 1'b0;
            gemv_err_done_r  <= 1'b0;
        end else begin
            gemv_err_done_r <= 1'b0;
            if (start_i && !any_busy_w) begin
                if (cfg_gemv_mode_i) begin
                    last_mode_gemv_r <= 1'b1;
                    if (gemv_cfg_ok_w) begin
                        gemv_err_r    <= 1'b0;
                        gemv_active_r <= 1'b1;
                    end else begin
                        gemv_err_r      <= 1'b1;
                        gemv_err_done_r <= 1'b1;
                    end
                end else begin
                    last_mode_gemv_r <= 1'b0;
                    gemv_err_r       <= 1'b0;
                end
            end else if (gemv_active_r && post_done_w) begin
                gemv_active_r <= 1'b0;
            end
        end
    end

    // =========================================================================
    // DAY NOI NOI BO GIUA 3 KHOI CON
    // =========================================================================
    // Perf & Sat
    wire [31:0]  agu_p_busy, agu_p_fb, agu_p_wg, agu_p_dr, agu_p_cr, agu_sat_st;
    wire [255:0] agu_sat_mask;
    wire [31:0]  gv_p_busy, gv_p_fb, gv_p_wb, gv_p_dr, gv_p_cr, post_sat_st;
    wire [255:0] post_sat_mask;

    // Kenh MM2S/S2MM cua tung khoi
    wire [71:0]  agu_mm2s_cmd_td,  gv_a_cmd_td,  post_p_cmd_td;
    wire         agu_mm2s_cmd_tv,  gv_a_cmd_tv,  post_p_cmd_tv;
    wire         agu_mm2s_tready,  gv_a_tready,  post_p_tready;

    wire [71:0]  agu_s2mm_cmd_td,  post_s2mm_cmd_td;
    wire         agu_s2mm_cmd_tv,  post_s2mm_cmd_tv;
    wire [127:0] agu_s2mm_td,      post_s2mm_td;
    wire         agu_s2mm_tv,      post_s2mm_tv;
    wire         agu_s2mm_tlast,   post_s2mm_tlast;
    wire [15:0]  agu_s2mm_tkeep,   post_s2mm_tkeep;
    wire         agu_s2mm_sts_tr,  post_s2mm_sts_tr;

    // Shared requant wires
    wire         ext_rq_in_valid_w, ext_rq_ovalid_w;
    wire [511:0] ext_rq_acc_w, ext_rq_bias_w, ext_rq_mult_w, ext_rq_zp_w;
    wire [127:0] ext_rq_shift_w, ext_rq_odata_w;
    wire [15:0]  ext_rq_osat_w;

    // GEMV -> Post 16-lane INT32 stream
    wire [511:0] gv_c32_tdata;
    wire         gv_c32_tvalid, gv_c32_tready, gv_c32_tlast;
    wire [15:0]  gv_c32_ntile;

    // =========================================================================
    // Level 3A (P2): AXI-Stream 2-entry Skid Register Slice cho MM2S (HPC0)
    // Cat duong fanout 128-bit tu axi_datamover_0 sang PRAM/u_gbufB va u_abuf/u_pfifo
    // =========================================================================
    wire         mm2s_s_tready_w = !gemv_active_r ? agu_mm2s_tready :
                                   (gemv_a_loaded_w ? post_p_tready : gv_a_tready);
    reg          mm2s_m_valid_r, mm2s_m_last_r;
    (* dont_touch = "true" *) reg [127:0] mm2s_agu_tdata_r;
    (* dont_touch = "true" *) reg [127:0] mm2s_gv_tdata_r;
    reg          mm2s_k_valid_r, mm2s_k_last_r;
    reg  [127:0] mm2s_k_tdata_r;

    assign mm2s_tready = !mm2s_k_valid_r;

    always @(posedge CLK_i) begin
        if (!RST_i) begin
            mm2s_m_valid_r   <= 1'b0;
            mm2s_m_last_r    <= 1'b0;
            mm2s_agu_tdata_r <= 128'd0;
            mm2s_gv_tdata_r  <= 128'd0;
            mm2s_k_valid_r   <= 1'b0;
            mm2s_k_last_r    <= 1'b0;
            mm2s_k_tdata_r   <= 128'd0;
        end else begin
            if (!mm2s_k_valid_r) begin
                if (mm2s_m_valid_r && !mm2s_s_tready_w) begin
                    if (mm2s_tvalid) begin
                        mm2s_k_valid_r <= 1'b1;
                        mm2s_k_tdata_r <= mm2s_tdata;
                        mm2s_k_last_r  <= mm2s_tlast;
                    end
                end else begin
                    mm2s_m_valid_r <= mm2s_tvalid;
                    if (mm2s_tvalid) begin
                        mm2s_agu_tdata_r <= mm2s_tdata;
                        mm2s_gv_tdata_r  <= mm2s_tdata;
                        mm2s_m_last_r    <= mm2s_tlast;
                    end
                end
            end else begin
                if (mm2s_s_tready_w) begin
                    mm2s_m_valid_r   <= 1'b1;
                    mm2s_agu_tdata_r <= mm2s_k_tdata_r;
                    mm2s_gv_tdata_r  <= mm2s_k_tdata_r;
                    mm2s_m_last_r    <= mm2s_k_last_r;
                    mm2s_k_valid_r   <= 1'b0;
                end
            end
        end
    end

    // =========================================================================
    // 1. LOI 16x16 OS GEMM (u_l2_tiling_agu)
    // =========================================================================
    l2_tiling_agu #(
        .N(N), .M_BLK(M_BLK), .N_BLK(N_BLK), .K_BLK(K_BLK),
        .ADDR_W(ADDR_W), .DIM_W(DIM_W),
        .FIFO_DEPTH(FIFO_DEPTH), .BRAM_DEPTH(BRAM_DEPTH)
    ) u_l2_tiling_agu (
        .CLK_i(CLK_i), .RST_i(RST_i),
        .cfg_m_total_i(cfg_m_total_i),
        .cfg_n_total_i(cfg_n_total_i),
        .cfg_k_total_i(cfg_k_total_i),
        .cfg_k_dim_i(cfg_k_dim_i),
        .cfg_base_a_i(cfg_base_a_i),
        .cfg_base_b_i(cfg_base_b_i),
        .cfg_base_b1_i(cfg_base_b1_i),
        .cfg_base_b2_i(cfg_base_b2_i),
        .cfg_base_b3_i(cfg_base_b3_i),
        .cfg_base_c_i(cfg_base_c_i),
        .cfg_base_c32_i(cfg_base_c32_i),
        .cfg_base_param_i(cfg_base_param_i),
        .cfg_lda_i(cfg_lda_i),
        .cfg_ldb_i(cfg_ldb_i),
        .cfg_ldc_i(cfg_ldc_i),
        .cfg_ldc32_i(cfg_ldc32_i),
        .cfg_out_mode_i(cfg_out_mode_i),
        .cfg_b_packed_i(cfg_b_packed_i),
        .cfg_sat_sym_i(cfg_sat_sym_i),
        .cfg_b_striped_i(cfg_b_striped_i),
        .ext_rq_en_i(gemv_active_r),
        .ext_rq_in_valid_i(ext_rq_in_valid_w),
        .ext_rq_acc_i(ext_rq_acc_w),
        .ext_rq_bias_i(ext_rq_bias_w),
        .ext_rq_mult_i(ext_rq_mult_w),
        .ext_rq_shift_i(ext_rq_shift_w),
        .ext_rq_zp_i(ext_rq_zp_w),
        .ext_rq_ovalid_o(ext_rq_ovalid_w),
        .ext_rq_odata_o(ext_rq_odata_w),
        .ext_rq_osat_o(ext_rq_osat_w),
        .start_i(start_gemm_w), .busy_o(agu_busy_w), .done_o(agu_done_w), .err_o(agu_err_w),
        .perf_cyc_busy_o(agu_p_busy),
        .perf_cyc_fetch_b_o(agu_p_fb),
        .perf_cyc_wait_gbuf_o(agu_p_wg),
        .perf_cyc_drain_o(agu_p_dr),
        .perf_cyc_core_run_o(agu_p_cr),
        .sat_status_o(agu_sat_st),
        .sat_row_mask_o(agu_sat_mask),
        .mm2s_cmd_tdata(agu_mm2s_cmd_td),
        .mm2s_cmd_tvalid(agu_mm2s_cmd_tv),
        .mm2s_cmd_tready(!gemv_active_r && mm2s_cmd_tready),
        .mm2s_tdata(mm2s_agu_tdata_r),
        .mm2s_tvalid(!gemv_active_r && mm2s_m_valid_r),
        .mm2s_tready(agu_mm2s_tready),
        .mm2s_tlast(mm2s_m_last_r),
        .s2mm_cmd_tdata(agu_s2mm_cmd_td),
        .s2mm_cmd_tvalid(agu_s2mm_cmd_tv),
        .s2mm_cmd_tready(!gemv_active_r && s2mm_cmd_tready),
        .s2mm_tdata(agu_s2mm_td),
        .s2mm_tvalid(agu_s2mm_tv),
        .s2mm_tready(!gemv_active_r && s2mm_tready),
        .s2mm_tlast(agu_s2mm_tlast),
        .s2mm_tkeep(agu_s2mm_tkeep),
        .s2mm_sts_tdata(s2mm_sts_tdata),
        .s2mm_sts_tvalid(!gemv_active_r && s2mm_sts_tvalid),
        .s2mm_sts_tready(agu_s2mm_sts_tr)
    );

    // =========================================================================
    // 2. NHANH 64-MAC STREAMING GEMV (u_gemv_engine_64mac + u_gemv_post_s2mm)
    // =========================================================================
    gemv_engine_64mac #(
        .ADDR_W(ADDR_W), .DIM_W(DIM_W), .K_MAX(8192), .BFIFO_DEPTH(512)
    ) u_gemv_engine_64mac (
        .CLK_i(CLK_i), .RST_i(RST_i),
        .start_i(start_gemv_w),
        .cfg_n_total_i(cfg_n_total_i),
        .cfg_k_total_i(cfg_k_total_i),
        .cfg_base_a_i(cfg_base_a_i),
        .cfg_base_b0_i(cfg_base_b_i),
        .cfg_base_b1_i(cfg_base_b1_i),
        .cfg_base_b2_i(cfg_base_b2_i),
        .cfg_base_b3_i(cfg_base_b3_i),
        .busy_o(gemv_busy_w), .done_o(gemv_done_w), .err_o(gemv_err_w),
        .a_loaded_o(gemv_a_loaded_w),
        .perf_cyc_busy_o(gv_p_busy),
        .perf_cyc_fetch_b_o(gv_p_fb),
        .perf_cyc_wait_b_o(gv_p_wb),
        .perf_cyc_drain_o(gv_p_dr),
        .perf_cyc_core_run_o(gv_p_cr),
        .a_cmd_tdata(gv_a_cmd_td),
        .a_cmd_tvalid(gv_a_cmd_tv),
        .a_cmd_tready(gemv_active_r && !gemv_a_loaded_w && mm2s_cmd_tready),
        .a_tdata(mm2s_gv_tdata_r),
        .a_tvalid(gemv_active_r && !gemv_a_loaded_w && mm2s_m_valid_r),
        .a_tready(gv_a_tready),
        .a_tlast(mm2s_m_last_r),
        .b0_cmd_tdata(mm2s_b0_cmd_tdata), .b0_cmd_tvalid(mm2s_b0_cmd_tvalid), .b0_cmd_tready(mm2s_b0_cmd_tready),
        .b0_tdata(mm2s_b0_tdata),         .b0_tvalid(mm2s_b0_tvalid),         .b0_tready(mm2s_b0_tready), .b0_tlast(mm2s_b0_tlast),
        .b1_cmd_tdata(mm2s_b1_cmd_tdata), .b1_cmd_tvalid(mm2s_b1_cmd_tvalid), .b1_cmd_tready(mm2s_b1_cmd_tready),
        .b1_tdata(mm2s_b1_tdata),         .b1_tvalid(mm2s_b1_tvalid),         .b1_tready(mm2s_b1_tready), .b1_tlast(mm2s_b1_tlast),
        .b2_cmd_tdata(mm2s_b2_cmd_tdata), .b2_cmd_tvalid(mm2s_b2_cmd_tvalid), .b2_cmd_tready(mm2s_b2_cmd_tready),
        .b2_tdata(mm2s_b2_tdata),         .b2_tvalid(mm2s_b2_tvalid),         .b2_tready(mm2s_b2_tready), .b2_tlast(mm2s_b2_tlast),
        .b3_cmd_tdata(mm2s_b3_cmd_tdata), .b3_cmd_tvalid(mm2s_b3_cmd_tvalid), .b3_cmd_tready(mm2s_b3_cmd_tready),
        .b3_tdata(mm2s_b3_tdata),         .b3_tvalid(mm2s_b3_tvalid),         .b3_tready(mm2s_b3_tready), .b3_tlast(mm2s_b3_tlast),
        .m_axis_c32_tdata(gv_c32_tdata),
        .m_axis_c32_tvalid(gv_c32_tvalid),
        .m_axis_c32_tready(gv_c32_tready),
        .m_axis_c32_tlast(gv_c32_tlast),
        .m_axis_c32_ntile_o(gv_c32_ntile)
    );

    gemv_post_s2mm #(
        .ADDR_W(ADDR_W), .DIM_W(DIM_W), .PFIFO_DEPTH(512)
    ) u_gemv_post_s2mm (
        .CLK_i(CLK_i), .RST_i(RST_i),
        .start_i(start_gemv_w),
        .a_loaded_i(gemv_a_loaded_w),
        .cfg_n_total_i(cfg_n_total_i),
        .cfg_base_c_i(cfg_base_c_i),
        .cfg_base_c32_i(cfg_base_c32_i),
        .cfg_base_param_i(cfg_base_param_i),
        .cfg_out_mode_i(cfg_out_mode_i),
        .busy_o(post_busy_w),
        .done_o(post_done_w),
        .err_o(post_err_w),
        .sat_status_o(post_sat_st),
        .sat_row_mask_o(post_sat_mask),
        .s_c32_tdata(gv_c32_tdata),
        .s_c32_tvalid(gv_c32_tvalid),
        .s_c32_tready(gv_c32_tready),
        .s_c32_tlast(gv_c32_tlast),
        .s_c32_ntile(gv_c32_ntile),
        .p_cmd_tdata(post_p_cmd_td),
        .p_cmd_tvalid(post_p_cmd_tv),
        .p_cmd_tready(gemv_active_r && gemv_a_loaded_w && mm2s_cmd_tready),
        .p_tdata(mm2s_gv_tdata_r),
        .p_tvalid(gemv_active_r && gemv_a_loaded_w && mm2s_m_valid_r),
        .p_tready(post_p_tready),
        .p_tlast(mm2s_m_last_r),
        .rq_in_valid_o(ext_rq_in_valid_w),
        .rq_acc_o(ext_rq_acc_w),
        .rq_bias_o(ext_rq_bias_w),
        .rq_mult_o(ext_rq_mult_w),
        .rq_shift_o(ext_rq_shift_w),
        .rq_zp_o(ext_rq_zp_w),
        .rq_ovalid_i(ext_rq_ovalid_w),
        .rq_odata_i(ext_rq_odata_w),
        .rq_osat_i(ext_rq_osat_w),
        .s2mm_cmd_tdata(post_s2mm_cmd_td),
        .s2mm_cmd_tvalid(post_s2mm_cmd_tv),
        .s2mm_cmd_tready(gemv_active_r && s2mm_cmd_tready),
        .s2mm_tdata(post_s2mm_td),
        .s2mm_tvalid(post_s2mm_tv),
        .s2mm_tready(gemv_active_r && s2mm_tready),
        .s2mm_tlast(post_s2mm_tlast),
        .s2mm_tkeep(post_s2mm_tkeep),
        .s2mm_sts_tdata(s2mm_sts_tdata),
        .s2mm_sts_tvalid(gemv_active_r && s2mm_sts_tvalid),
        .s2mm_sts_tready(post_s2mm_sts_tr)
    );

    // =========================================================================
    // MUX NGO RA & KENH HPC0 (MM2S / S2MM)
    // =========================================================================
    assign mm2s_cmd_tdata  = !gemv_active_r ? agu_mm2s_cmd_td : (gemv_a_loaded_w ? post_p_cmd_td : gv_a_cmd_td);
    assign mm2s_cmd_tvalid = !gemv_active_r ? agu_mm2s_cmd_tv : (gemv_a_loaded_w ? post_p_cmd_tv : gv_a_cmd_tv);

    assign s2mm_cmd_tdata  = gemv_active_r ? post_s2mm_cmd_td : agu_s2mm_cmd_td;
    assign s2mm_cmd_tvalid = gemv_active_r ? post_s2mm_cmd_tv : agu_s2mm_cmd_tv;
    assign s2mm_tdata      = gemv_active_r ? post_s2mm_td     : agu_s2mm_td;
    assign s2mm_tvalid     = gemv_active_r ? post_s2mm_tv     : agu_s2mm_tv;
    assign s2mm_tlast      = gemv_active_r ? post_s2mm_tlast  : agu_s2mm_tlast;
    assign s2mm_tkeep      = gemv_active_r ? post_s2mm_tkeep  : agu_s2mm_tkeep;
    assign s2mm_sts_tready = gemv_active_r ? post_s2mm_sts_tr : agu_s2mm_sts_tr;

    // Bo dem busy tong cho GEMV (dem ca thoi gian cho S2MM status sau khi engine xong)
    reg [31:0] gv_tot_busy_r;
    always @(posedge CLK_i) begin
        if (!RST_i) gv_tot_busy_r <= 32'd0;
        else if (start_gemv_w) gv_tot_busy_r <= 32'd0;
        else if (gemv_active_r) gv_tot_busy_r <= gv_tot_busy_r + 32'd1;
    end

    // All five CMD/STS interfaces use CLK_i. Always consume status, including
    // error-only completions that do not supply enough data for the core.
    wire [4:0] read_issue_w, read_reply_w, read_failed_w;
    assign mm2s_sts_tready = 1'b1;
    assign read_issue_w[0] = mm2s_cmd_tvalid && mm2s_cmd_tready;
    assign read_reply_w[0] = mm2s_sts_tvalid && mm2s_sts_tready;
    assign read_failed_w[0] = read_reply_w[0] && (mm2s_sts_tdata[7:4] != 4'h8);
    assign mm2s_b0_sts_tready = 1'b1;
    assign read_issue_w[1] = mm2s_b0_cmd_tvalid && mm2s_b0_cmd_tready;
    assign read_reply_w[1] = mm2s_b0_sts_tvalid && mm2s_b0_sts_tready;
    assign read_failed_w[1] = read_reply_w[1] && (mm2s_b0_sts_tdata[7:4] != 4'h8);
    assign mm2s_b1_sts_tready = 1'b1;
    assign read_issue_w[2] = mm2s_b1_cmd_tvalid && mm2s_b1_cmd_tready;
    assign read_reply_w[2] = mm2s_b1_sts_tvalid && mm2s_b1_sts_tready;
    assign read_failed_w[2] = read_reply_w[2] && (mm2s_b1_sts_tdata[7:4] != 4'h8);
    assign mm2s_b2_sts_tready = 1'b1;
    assign read_issue_w[3] = mm2s_b2_cmd_tvalid && mm2s_b2_cmd_tready;
    assign read_reply_w[3] = mm2s_b2_sts_tvalid && mm2s_b2_sts_tready;
    assign read_failed_w[3] = read_reply_w[3] && (mm2s_b2_sts_tdata[7:4] != 4'h8);
    assign mm2s_b3_sts_tready = 1'b1;
    assign read_issue_w[4] = mm2s_b3_cmd_tvalid && mm2s_b3_cmd_tready;
    assign read_reply_w[4] = mm2s_b3_sts_tvalid && mm2s_b3_sts_tready;
    assign read_failed_w[4] = read_reply_w[4] && (mm2s_b3_sts_tdata[7:4] != 4'h8);

    // Separate counters: one port must never retire another port's command.
    // 16 bits exceeds the DataMover command FIFO plus in-flight burst capacity.
    wire [4:0] pending_w;
    genvar port_idx;
    generate
        for (port_idx=0; port_idx<5; port_idx=port_idx+1) begin : read_tracker
            reg [15:0] outstanding_r;
            always @(posedge CLK_i) begin
                if (!RST_i) outstanding_r <= 16'd0;
                else case ({read_issue_w[port_idx],read_reply_w[port_idx]})
                    2'b10: outstanding_r <= outstanding_r + 16'd1;
                    2'b01: if (outstanding_r != 0) outstanding_r <= outstanding_r - 16'd1;
                    default: outstanding_r <= outstanding_r;
                endcase
            end
            assign pending_w[port_idx] = |outstanding_r;
        end
    endgenerate

    wire core_done_w = gemv_active_r ? post_done_w : (gemv_err_done_r || agu_done_w);
    wire job_start_w = start_i && !any_busy_w;
    wire draining_w = |pending_w || |read_issue_w;
    reg read_err_r;
    always @(posedge CLK_i) begin
        if (!RST_i) begin
            read_err_r <= 1'b0;
            wait_read_status_r <= 1'b0;
        end else begin
            if (job_start_w) read_err_r <= 1'b0;
            if (|read_failed_w) read_err_r <= 1'b1;
            if (core_done_w) wait_read_status_r <= draining_w;
            else if (!draining_w) wait_read_status_r <= 1'b0;
        end
    end

    assign busy_o = wait_read_status_r || (core_done_w && draining_w) ||
                    (gemv_active_r ? (gemv_busy_w || post_busy_w) : agu_busy_w);
    assign done_o = (core_done_w || wait_read_status_r) && !draining_w;
    // Sticky until the next accepted job. ERR while BUSY does not release DMA buffers.
    assign err_o = read_err_r ||
                   (last_mode_gemv_r ? (gemv_err_r || gemv_err_w || post_err_w) : agu_err_w);
    assign perf_cyc_busy_o      = last_mode_gemv_r ? gv_tot_busy_r : agu_p_busy;
    assign perf_cyc_fetch_b_o   = last_mode_gemv_r ? gv_p_fb       : agu_p_fb;
    assign perf_cyc_wait_gbuf_o = last_mode_gemv_r ? gv_p_wb       : agu_p_wg;
    assign perf_cyc_drain_o     = last_mode_gemv_r ? gv_p_dr       : agu_p_dr;
    assign perf_cyc_core_run_o  = last_mode_gemv_r ? gv_p_cr       : agu_p_cr;
    assign sat_status_o         = last_mode_gemv_r ? post_sat_st   : agu_sat_st;
    assign sat_row_mask_o       = last_mode_gemv_r ? post_sat_mask : agu_sat_mask;

endmodule
`default_nettype wire
