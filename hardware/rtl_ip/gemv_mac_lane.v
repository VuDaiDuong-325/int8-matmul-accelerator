`timescale 1ns / 1ps
`default_nettype none
// =============================================================================
// Module : gemv_mac_lane
// Project: INT8 GEMM/GEMV Accelerator — Kria KR260 (Level 3A W5 + P5)
//
// Single-DSP48E2 INT8xINT8 -> INT32 MACC lane (AREG + BREG + MREG + PREG).
// Theo dung mau mac_core.v: KHONG reset thanh ghi datapath (a_r, b_r, m_r, p_r)
// de Vivado hut tron ca 4 thanh ghi vao DUNG 1 DSP48E2/lane (64 DSP cho 64 lane).
// =============================================================================
(* use_dsp = "yes" *)
module gemv_mac_lane (
    input  wire               CLK_i,
    input  wire               v_s1_i,
    input  wire               v_s2_i,
    input  wire               v_s3_i,
    input  wire               k_first_s3_i,
    input  wire signed [7:0]  a_i,
    input  wire signed [7:0]  b_i,
    output wire signed [31:0] acc_o
);
    reg signed [7:0]  a_r = 8'sd0;
    reg signed [7:0]  b_r = 8'sd0;
    reg signed [15:0] m_r = 16'sd0;
    reg signed [31:0] p_r = 32'sd0;

    always @(posedge CLK_i) begin
        if (v_s1_i) begin
            a_r <= a_i;
            b_r <= b_i;
        end
        if (v_s2_i) begin
            m_r <= a_r * b_r;
        end
        if (v_s3_i) begin
            if (k_first_s3_i)
                p_r <= m_r;
            else
                p_r <= p_r + m_r;
        end
    end

    assign acc_o = p_r;
endmodule
`default_nettype wire
