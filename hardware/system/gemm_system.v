//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2025.2 (win64) Build 6299465 Fri Nov 14 19:35:11 GMT 2025
//Date        : Tue Dec 29 16:01:52 2026
//Host        : Admin running 64-bit major release  (build 9200)
//Command     : generate_target gemm_system.bd
//Design      : gemm_system
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CORE_GENERATION_INFO = "gemm_system,IP_Integrator,{x_ipVendor=xilinx.com,x_ipLibrary=BlockDiagram,x_ipName=gemm_system,x_ipVersion=1.00.a,x_ipLanguage=VERILOG,numBlks=17,numReposBlks=17,numNonXlnxBlks=0,numHierBlks=0,maxHierDepth=0,numSysgenBlks=0,numHlsBlks=0,numHdlrefBlks=2,numPkgbdBlks=0,bdsource=USER,synth_mode=Hierarchical}" *) (* HW_HANDOFF = "gemm_system.hwdef" *) 
module gemm_system
   ();

  wire [7:0]axi_datamover_0_M_AXIS_MM2S_STS_TDATA;
  wire axi_datamover_0_M_AXIS_MM2S_STS_TREADY;
  wire axi_datamover_0_M_AXIS_MM2S_STS_TVALID;
  wire [127:0]axi_datamover_0_M_AXIS_MM2S_TDATA;
  wire axi_datamover_0_M_AXIS_MM2S_TLAST;
  wire axi_datamover_0_M_AXIS_MM2S_TREADY;
  wire axi_datamover_0_M_AXIS_MM2S_TVALID;
  wire [7:0]axi_datamover_0_M_AXIS_S2MM_STS_TDATA;
  wire axi_datamover_0_M_AXIS_S2MM_STS_TREADY;
  wire axi_datamover_0_M_AXIS_S2MM_STS_TVALID;
  wire [31:0]axi_datamover_0_M_AXI_MM2S_ARADDR;
  wire [1:0]axi_datamover_0_M_AXI_MM2S_ARBURST;
  wire [3:0]axi_datamover_0_M_AXI_MM2S_ARCACHE;
  wire [3:0]axi_datamover_0_M_AXI_MM2S_ARID;
  wire [7:0]axi_datamover_0_M_AXI_MM2S_ARLEN;
  wire [2:0]axi_datamover_0_M_AXI_MM2S_ARPROT;
  wire axi_datamover_0_M_AXI_MM2S_ARREADY;
  wire [2:0]axi_datamover_0_M_AXI_MM2S_ARSIZE;
  wire [3:0]axi_datamover_0_M_AXI_MM2S_ARUSER;
  wire axi_datamover_0_M_AXI_MM2S_ARVALID;
  wire [127:0]axi_datamover_0_M_AXI_MM2S_RDATA;
  wire axi_datamover_0_M_AXI_MM2S_RLAST;
  wire axi_datamover_0_M_AXI_MM2S_RREADY;
  wire [1:0]axi_datamover_0_M_AXI_MM2S_RRESP;
  wire axi_datamover_0_M_AXI_MM2S_RVALID;
  wire [31:0]axi_datamover_0_M_AXI_S2MM_AWADDR;
  wire [1:0]axi_datamover_0_M_AXI_S2MM_AWBURST;
  wire [3:0]axi_datamover_0_M_AXI_S2MM_AWCACHE;
  wire [3:0]axi_datamover_0_M_AXI_S2MM_AWID;
  wire [7:0]axi_datamover_0_M_AXI_S2MM_AWLEN;
  wire [2:0]axi_datamover_0_M_AXI_S2MM_AWPROT;
  wire axi_datamover_0_M_AXI_S2MM_AWREADY;
  wire [2:0]axi_datamover_0_M_AXI_S2MM_AWSIZE;
  wire [3:0]axi_datamover_0_M_AXI_S2MM_AWUSER;
  wire axi_datamover_0_M_AXI_S2MM_AWVALID;
  wire axi_datamover_0_M_AXI_S2MM_BREADY;
  wire [1:0]axi_datamover_0_M_AXI_S2MM_BRESP;
  wire axi_datamover_0_M_AXI_S2MM_BVALID;
  wire [127:0]axi_datamover_0_M_AXI_S2MM_WDATA;
  wire axi_datamover_0_M_AXI_S2MM_WLAST;
  wire axi_datamover_0_M_AXI_S2MM_WREADY;
  wire [15:0]axi_datamover_0_M_AXI_S2MM_WSTRB;
  wire axi_datamover_0_M_AXI_S2MM_WVALID;
  wire [7:0]axi_datamover_b0_M_AXIS_MM2S_STS_TDATA;
  wire axi_datamover_b0_M_AXIS_MM2S_STS_TREADY;
  wire axi_datamover_b0_M_AXIS_MM2S_STS_TVALID;
  wire [127:0]axi_datamover_b0_M_AXIS_MM2S_TDATA;
  wire axi_datamover_b0_M_AXIS_MM2S_TLAST;
  wire axi_datamover_b0_M_AXIS_MM2S_TREADY;
  wire axi_datamover_b0_M_AXIS_MM2S_TVALID;
  wire [31:0]axi_datamover_b0_M_AXI_MM2S_ARADDR;
  wire [1:0]axi_datamover_b0_M_AXI_MM2S_ARBURST;
  wire [3:0]axi_datamover_b0_M_AXI_MM2S_ARCACHE;
  wire [3:0]axi_datamover_b0_M_AXI_MM2S_ARID;
  wire [7:0]axi_datamover_b0_M_AXI_MM2S_ARLEN;
  wire [2:0]axi_datamover_b0_M_AXI_MM2S_ARPROT;
  wire axi_datamover_b0_M_AXI_MM2S_ARREADY;
  wire [2:0]axi_datamover_b0_M_AXI_MM2S_ARSIZE;
  wire [3:0]axi_datamover_b0_M_AXI_MM2S_ARUSER;
  wire axi_datamover_b0_M_AXI_MM2S_ARVALID;
  wire [127:0]axi_datamover_b0_M_AXI_MM2S_RDATA;
  wire axi_datamover_b0_M_AXI_MM2S_RLAST;
  wire axi_datamover_b0_M_AXI_MM2S_RREADY;
  wire [1:0]axi_datamover_b0_M_AXI_MM2S_RRESP;
  wire axi_datamover_b0_M_AXI_MM2S_RVALID;
  wire [7:0]axi_datamover_b1_M_AXIS_MM2S_STS_TDATA;
  wire axi_datamover_b1_M_AXIS_MM2S_STS_TREADY;
  wire axi_datamover_b1_M_AXIS_MM2S_STS_TVALID;
  wire [127:0]axi_datamover_b1_M_AXIS_MM2S_TDATA;
  wire axi_datamover_b1_M_AXIS_MM2S_TLAST;
  wire axi_datamover_b1_M_AXIS_MM2S_TREADY;
  wire axi_datamover_b1_M_AXIS_MM2S_TVALID;
  wire [31:0]axi_datamover_b1_M_AXI_MM2S_ARADDR;
  wire [1:0]axi_datamover_b1_M_AXI_MM2S_ARBURST;
  wire [3:0]axi_datamover_b1_M_AXI_MM2S_ARCACHE;
  wire [3:0]axi_datamover_b1_M_AXI_MM2S_ARID;
  wire [7:0]axi_datamover_b1_M_AXI_MM2S_ARLEN;
  wire [2:0]axi_datamover_b1_M_AXI_MM2S_ARPROT;
  wire axi_datamover_b1_M_AXI_MM2S_ARREADY;
  wire [2:0]axi_datamover_b1_M_AXI_MM2S_ARSIZE;
  wire [3:0]axi_datamover_b1_M_AXI_MM2S_ARUSER;
  wire axi_datamover_b1_M_AXI_MM2S_ARVALID;
  wire [127:0]axi_datamover_b1_M_AXI_MM2S_RDATA;
  wire axi_datamover_b1_M_AXI_MM2S_RLAST;
  wire axi_datamover_b1_M_AXI_MM2S_RREADY;
  wire [1:0]axi_datamover_b1_M_AXI_MM2S_RRESP;
  wire axi_datamover_b1_M_AXI_MM2S_RVALID;
  wire [7:0]axi_datamover_b2_M_AXIS_MM2S_STS_TDATA;
  wire axi_datamover_b2_M_AXIS_MM2S_STS_TREADY;
  wire axi_datamover_b2_M_AXIS_MM2S_STS_TVALID;
  wire [127:0]axi_datamover_b2_M_AXIS_MM2S_TDATA;
  wire axi_datamover_b2_M_AXIS_MM2S_TLAST;
  wire axi_datamover_b2_M_AXIS_MM2S_TREADY;
  wire axi_datamover_b2_M_AXIS_MM2S_TVALID;
  wire [31:0]axi_datamover_b2_M_AXI_MM2S_ARADDR;
  wire [1:0]axi_datamover_b2_M_AXI_MM2S_ARBURST;
  wire [3:0]axi_datamover_b2_M_AXI_MM2S_ARCACHE;
  wire [3:0]axi_datamover_b2_M_AXI_MM2S_ARID;
  wire [7:0]axi_datamover_b2_M_AXI_MM2S_ARLEN;
  wire [2:0]axi_datamover_b2_M_AXI_MM2S_ARPROT;
  wire axi_datamover_b2_M_AXI_MM2S_ARREADY;
  wire [2:0]axi_datamover_b2_M_AXI_MM2S_ARSIZE;
  wire [3:0]axi_datamover_b2_M_AXI_MM2S_ARUSER;
  wire axi_datamover_b2_M_AXI_MM2S_ARVALID;
  wire [127:0]axi_datamover_b2_M_AXI_MM2S_RDATA;
  wire axi_datamover_b2_M_AXI_MM2S_RLAST;
  wire axi_datamover_b2_M_AXI_MM2S_RREADY;
  wire [1:0]axi_datamover_b2_M_AXI_MM2S_RRESP;
  wire axi_datamover_b2_M_AXI_MM2S_RVALID;
  wire [7:0]axi_datamover_b3_M_AXIS_MM2S_STS_TDATA;
  wire axi_datamover_b3_M_AXIS_MM2S_STS_TREADY;
  wire axi_datamover_b3_M_AXIS_MM2S_STS_TVALID;
  wire [127:0]axi_datamover_b3_M_AXIS_MM2S_TDATA;
  wire axi_datamover_b3_M_AXIS_MM2S_TLAST;
  wire axi_datamover_b3_M_AXIS_MM2S_TREADY;
  wire axi_datamover_b3_M_AXIS_MM2S_TVALID;
  wire [31:0]axi_datamover_b3_M_AXI_MM2S_ARADDR;
  wire [1:0]axi_datamover_b3_M_AXI_MM2S_ARBURST;
  wire [3:0]axi_datamover_b3_M_AXI_MM2S_ARCACHE;
  wire [3:0]axi_datamover_b3_M_AXI_MM2S_ARID;
  wire [7:0]axi_datamover_b3_M_AXI_MM2S_ARLEN;
  wire [2:0]axi_datamover_b3_M_AXI_MM2S_ARPROT;
  wire axi_datamover_b3_M_AXI_MM2S_ARREADY;
  wire [2:0]axi_datamover_b3_M_AXI_MM2S_ARSIZE;
  wire [3:0]axi_datamover_b3_M_AXI_MM2S_ARUSER;
  wire axi_datamover_b3_M_AXI_MM2S_ARVALID;
  wire [127:0]axi_datamover_b3_M_AXI_MM2S_RDATA;
  wire axi_datamover_b3_M_AXI_MM2S_RLAST;
  wire axi_datamover_b3_M_AXI_MM2S_RREADY;
  wire [1:0]axi_datamover_b3_M_AXI_MM2S_RRESP;
  wire axi_datamover_b3_M_AXI_MM2S_RVALID;
  wire [11:0]axi_smc_M00_AXI_ARADDR;
  wire [2:0]axi_smc_M00_AXI_ARPROT;
  wire axi_smc_M00_AXI_ARREADY;
  wire axi_smc_M00_AXI_ARVALID;
  wire [11:0]axi_smc_M00_AXI_AWADDR;
  wire [2:0]axi_smc_M00_AXI_AWPROT;
  wire axi_smc_M00_AXI_AWREADY;
  wire axi_smc_M00_AXI_AWVALID;
  wire axi_smc_M00_AXI_BREADY;
  wire [1:0]axi_smc_M00_AXI_BRESP;
  wire axi_smc_M00_AXI_BVALID;
  wire [31:0]axi_smc_M00_AXI_RDATA;
  wire axi_smc_M00_AXI_RREADY;
  wire [1:0]axi_smc_M00_AXI_RRESP;
  wire axi_smc_M00_AXI_RVALID;
  wire [31:0]axi_smc_M00_AXI_WDATA;
  wire axi_smc_M00_AXI_WREADY;
  wire [3:0]axi_smc_M00_AXI_WSTRB;
  wire axi_smc_M00_AXI_WVALID;
  wire clk_wiz_0_clk_out1;
  wire clk_wiz_0_locked;
  wire gemm_l2_axi_lite_regs_0_cfg_b_packed_o;
  wire gemm_l2_axi_lite_regs_0_cfg_b_striped_o;
  wire [31:0]gemm_l2_axi_lite_regs_0_cfg_base_a_o1;
  wire [31:0]gemm_l2_axi_lite_regs_0_cfg_base_b1_o;
  wire [31:0]gemm_l2_axi_lite_regs_0_cfg_base_b2_o;
  wire [31:0]gemm_l2_axi_lite_regs_0_cfg_base_b3_o;
  wire [31:0]gemm_l2_axi_lite_regs_0_cfg_base_b_o1;
  wire [31:0]gemm_l2_axi_lite_regs_0_cfg_base_c32_o;
  wire [31:0]gemm_l2_axi_lite_regs_0_cfg_base_c_o1;
  wire [31:0]gemm_l2_axi_lite_regs_0_cfg_base_param_o;
  wire gemm_l2_axi_lite_regs_0_cfg_gemv_mode_o;
  wire [19:0]gemm_l2_axi_lite_regs_0_cfg_k_dim_o1;
  wire [19:0]gemm_l2_axi_lite_regs_0_cfg_k_total_o1;
  wire [31:0]gemm_l2_axi_lite_regs_0_cfg_lda_o;
  wire [31:0]gemm_l2_axi_lite_regs_0_cfg_ldb_o;
  wire [31:0]gemm_l2_axi_lite_regs_0_cfg_ldc32_o;
  wire [31:0]gemm_l2_axi_lite_regs_0_cfg_ldc_o;
  wire [19:0]gemm_l2_axi_lite_regs_0_cfg_m_total_o1;
  wire [19:0]gemm_l2_axi_lite_regs_0_cfg_n_total_o1;
  wire [1:0]gemm_l2_axi_lite_regs_0_cfg_out_mode_o;
  wire gemm_l2_axi_lite_regs_0_cfg_sat_sym_o;
  wire gemm_l2_axi_lite_regs_0_irq;
  wire gemm_l2_axi_lite_regs_0_start_o1;
  wire gemm_top_l2_0_busy_o1;
  wire gemm_top_l2_0_done_o1;
  wire gemm_top_l2_0_err_o;
  wire [71:0]gemm_top_l2_0_mm2s_b0_cmd_TDATA;
  wire gemm_top_l2_0_mm2s_b0_cmd_TREADY;
  wire gemm_top_l2_0_mm2s_b0_cmd_TVALID;
  wire [71:0]gemm_top_l2_0_mm2s_b1_cmd_TDATA;
  wire gemm_top_l2_0_mm2s_b1_cmd_TREADY;
  wire gemm_top_l2_0_mm2s_b1_cmd_TVALID;
  wire [71:0]gemm_top_l2_0_mm2s_b2_cmd_TDATA;
  wire gemm_top_l2_0_mm2s_b2_cmd_TREADY;
  wire gemm_top_l2_0_mm2s_b2_cmd_TVALID;
  wire [71:0]gemm_top_l2_0_mm2s_b3_cmd_TDATA;
  wire gemm_top_l2_0_mm2s_b3_cmd_TREADY;
  wire gemm_top_l2_0_mm2s_b3_cmd_TVALID;
  wire [71:0]gemm_top_l2_0_mm2s_cmd_TDATA;
  wire gemm_top_l2_0_mm2s_cmd_TREADY;
  wire gemm_top_l2_0_mm2s_cmd_TVALID;
  wire [31:0]gemm_top_l2_0_perf_cyc_busy_o;
  wire [31:0]gemm_top_l2_0_perf_cyc_core_run_o;
  wire [31:0]gemm_top_l2_0_perf_cyc_drain_o;
  wire [31:0]gemm_top_l2_0_perf_cyc_fetch_b_o;
  wire [31:0]gemm_top_l2_0_perf_cyc_wait_gbuf_o;
  wire [127:0]gemm_top_l2_0_s2mm_TDATA;
  wire [15:0]gemm_top_l2_0_s2mm_TKEEP;
  wire gemm_top_l2_0_s2mm_TLAST;
  wire gemm_top_l2_0_s2mm_TREADY;
  wire gemm_top_l2_0_s2mm_TVALID;
  wire [71:0]gemm_top_l2_0_s2mm_cmd_TDATA;
  wire gemm_top_l2_0_s2mm_cmd_TREADY;
  wire gemm_top_l2_0_s2mm_cmd_TVALID;
  wire [255:0]gemm_top_l2_0_sat_row_mask_o;
  wire [31:0]gemm_top_l2_0_sat_status_o;
  wire [0:0]rst_ps8_0_99M_interconnect_aresetn;
  wire [0:0]rst_ps8_0_99M_peripheral_aresetn;
  wire [48:0]smartconnect_0_M00_AXI_ARADDR;
  wire [1:0]smartconnect_0_M00_AXI_ARBURST;
  wire [3:0]smartconnect_0_M00_AXI_ARCACHE;
  wire [7:0]smartconnect_0_M00_AXI_ARLEN;
  wire [0:0]smartconnect_0_M00_AXI_ARLOCK;
  wire [2:0]smartconnect_0_M00_AXI_ARPROT;
  wire [3:0]smartconnect_0_M00_AXI_ARQOS;
  wire smartconnect_0_M00_AXI_ARREADY;
  wire [2:0]smartconnect_0_M00_AXI_ARSIZE;
  wire [3:0]smartconnect_0_M00_AXI_ARUSER;
  wire smartconnect_0_M00_AXI_ARVALID;
  wire [48:0]smartconnect_0_M00_AXI_AWADDR;
  wire [1:0]smartconnect_0_M00_AXI_AWBURST;
  wire [3:0]smartconnect_0_M00_AXI_AWCACHE;
  wire [7:0]smartconnect_0_M00_AXI_AWLEN;
  wire [0:0]smartconnect_0_M00_AXI_AWLOCK;
  wire [2:0]smartconnect_0_M00_AXI_AWPROT;
  wire [3:0]smartconnect_0_M00_AXI_AWQOS;
  wire smartconnect_0_M00_AXI_AWREADY;
  wire [2:0]smartconnect_0_M00_AXI_AWSIZE;
  wire [3:0]smartconnect_0_M00_AXI_AWUSER;
  wire smartconnect_0_M00_AXI_AWVALID;
  wire smartconnect_0_M00_AXI_BREADY;
  wire [1:0]smartconnect_0_M00_AXI_BRESP;
  wire smartconnect_0_M00_AXI_BVALID;
  wire [127:0]smartconnect_0_M00_AXI_RDATA;
  wire smartconnect_0_M00_AXI_RLAST;
  wire smartconnect_0_M00_AXI_RREADY;
  wire [1:0]smartconnect_0_M00_AXI_RRESP;
  wire smartconnect_0_M00_AXI_RVALID;
  wire [127:0]smartconnect_0_M00_AXI_WDATA;
  wire smartconnect_0_M00_AXI_WLAST;
  wire smartconnect_0_M00_AXI_WREADY;
  wire [15:0]smartconnect_0_M00_AXI_WSTRB;
  wire smartconnect_0_M00_AXI_WVALID;
  wire [48:0]smartconnect_b0_M00_AXI_ARADDR;
  wire [1:0]smartconnect_b0_M00_AXI_ARBURST;
  wire [3:0]smartconnect_b0_M00_AXI_ARCACHE;
  wire [7:0]smartconnect_b0_M00_AXI_ARLEN;
  wire [0:0]smartconnect_b0_M00_AXI_ARLOCK;
  wire [2:0]smartconnect_b0_M00_AXI_ARPROT;
  wire [3:0]smartconnect_b0_M00_AXI_ARQOS;
  wire smartconnect_b0_M00_AXI_ARREADY;
  wire [2:0]smartconnect_b0_M00_AXI_ARSIZE;
  wire [3:0]smartconnect_b0_M00_AXI_ARUSER;
  wire smartconnect_b0_M00_AXI_ARVALID;
  wire [127:0]smartconnect_b0_M00_AXI_RDATA;
  wire smartconnect_b0_M00_AXI_RLAST;
  wire smartconnect_b0_M00_AXI_RREADY;
  wire [1:0]smartconnect_b0_M00_AXI_RRESP;
  wire smartconnect_b0_M00_AXI_RVALID;
  wire [48:0]smartconnect_b1_M00_AXI_ARADDR;
  wire [1:0]smartconnect_b1_M00_AXI_ARBURST;
  wire [3:0]smartconnect_b1_M00_AXI_ARCACHE;
  wire [7:0]smartconnect_b1_M00_AXI_ARLEN;
  wire [0:0]smartconnect_b1_M00_AXI_ARLOCK;
  wire [2:0]smartconnect_b1_M00_AXI_ARPROT;
  wire [3:0]smartconnect_b1_M00_AXI_ARQOS;
  wire smartconnect_b1_M00_AXI_ARREADY;
  wire [2:0]smartconnect_b1_M00_AXI_ARSIZE;
  wire [3:0]smartconnect_b1_M00_AXI_ARUSER;
  wire smartconnect_b1_M00_AXI_ARVALID;
  wire [127:0]smartconnect_b1_M00_AXI_RDATA;
  wire smartconnect_b1_M00_AXI_RLAST;
  wire smartconnect_b1_M00_AXI_RREADY;
  wire [1:0]smartconnect_b1_M00_AXI_RRESP;
  wire smartconnect_b1_M00_AXI_RVALID;
  wire [48:0]smartconnect_b2_M00_AXI_ARADDR;
  wire [1:0]smartconnect_b2_M00_AXI_ARBURST;
  wire [3:0]smartconnect_b2_M00_AXI_ARCACHE;
  wire [7:0]smartconnect_b2_M00_AXI_ARLEN;
  wire [0:0]smartconnect_b2_M00_AXI_ARLOCK;
  wire [2:0]smartconnect_b2_M00_AXI_ARPROT;
  wire [3:0]smartconnect_b2_M00_AXI_ARQOS;
  wire smartconnect_b2_M00_AXI_ARREADY;
  wire [2:0]smartconnect_b2_M00_AXI_ARSIZE;
  wire [3:0]smartconnect_b2_M00_AXI_ARUSER;
  wire smartconnect_b2_M00_AXI_ARVALID;
  wire [127:0]smartconnect_b2_M00_AXI_RDATA;
  wire smartconnect_b2_M00_AXI_RLAST;
  wire smartconnect_b2_M00_AXI_RREADY;
  wire [1:0]smartconnect_b2_M00_AXI_RRESP;
  wire smartconnect_b2_M00_AXI_RVALID;
  wire [48:0]smartconnect_b3_M00_AXI_ARADDR;
  wire [1:0]smartconnect_b3_M00_AXI_ARBURST;
  wire [3:0]smartconnect_b3_M00_AXI_ARCACHE;
  wire [7:0]smartconnect_b3_M00_AXI_ARLEN;
  wire [0:0]smartconnect_b3_M00_AXI_ARLOCK;
  wire [2:0]smartconnect_b3_M00_AXI_ARPROT;
  wire [3:0]smartconnect_b3_M00_AXI_ARQOS;
  wire smartconnect_b3_M00_AXI_ARREADY;
  wire [2:0]smartconnect_b3_M00_AXI_ARSIZE;
  wire [3:0]smartconnect_b3_M00_AXI_ARUSER;
  wire smartconnect_b3_M00_AXI_ARVALID;
  wire [127:0]smartconnect_b3_M00_AXI_RDATA;
  wire smartconnect_b3_M00_AXI_RLAST;
  wire smartconnect_b3_M00_AXI_RREADY;
  wire [1:0]smartconnect_b3_M00_AXI_RRESP;
  wire smartconnect_b3_M00_AXI_RVALID;
  wire [0:0]xlconcat_0_dout;
  wire [39:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARADDR;
  wire [1:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARBURST;
  wire [3:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARCACHE;
  wire [15:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARID;
  wire [7:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARLEN;
  wire zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARLOCK;
  wire [2:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARPROT;
  wire [3:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARQOS;
  wire zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARREADY;
  wire [2:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARSIZE;
  wire [15:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARUSER;
  wire zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARVALID;
  wire [39:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWADDR;
  wire [1:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWBURST;
  wire [3:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWCACHE;
  wire [15:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWID;
  wire [7:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWLEN;
  wire zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWLOCK;
  wire [2:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWPROT;
  wire [3:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWQOS;
  wire zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWREADY;
  wire [2:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWSIZE;
  wire [15:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWUSER;
  wire zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWVALID;
  wire [15:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_BID;
  wire zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_BREADY;
  wire [1:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_BRESP;
  wire zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_BVALID;
  wire [127:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RDATA;
  wire [15:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RID;
  wire zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RLAST;
  wire zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RREADY;
  wire [1:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RRESP;
  wire zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RVALID;
  wire [127:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_WDATA;
  wire zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_WLAST;
  wire zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_WREADY;
  wire [15:0]zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_WSTRB;
  wire zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_WVALID;
  wire zynq_ultra_ps_e_0_pl_clk0;
  wire zynq_ultra_ps_e_0_pl_resetn0;

  gemm_system_axi_datamover_0_0 axi_datamover_0
       (.m_axi_mm2s_aclk(clk_wiz_0_clk_out1),
        .m_axi_mm2s_araddr(axi_datamover_0_M_AXI_MM2S_ARADDR),
        .m_axi_mm2s_arburst(axi_datamover_0_M_AXI_MM2S_ARBURST),
        .m_axi_mm2s_arcache(axi_datamover_0_M_AXI_MM2S_ARCACHE),
        .m_axi_mm2s_aresetn(rst_ps8_0_99M_peripheral_aresetn),
        .m_axi_mm2s_arid(axi_datamover_0_M_AXI_MM2S_ARID),
        .m_axi_mm2s_arlen(axi_datamover_0_M_AXI_MM2S_ARLEN),
        .m_axi_mm2s_arprot(axi_datamover_0_M_AXI_MM2S_ARPROT),
        .m_axi_mm2s_arready(axi_datamover_0_M_AXI_MM2S_ARREADY),
        .m_axi_mm2s_arsize(axi_datamover_0_M_AXI_MM2S_ARSIZE),
        .m_axi_mm2s_aruser(axi_datamover_0_M_AXI_MM2S_ARUSER),
        .m_axi_mm2s_arvalid(axi_datamover_0_M_AXI_MM2S_ARVALID),
        .m_axi_mm2s_rdata(axi_datamover_0_M_AXI_MM2S_RDATA),
        .m_axi_mm2s_rlast(axi_datamover_0_M_AXI_MM2S_RLAST),
        .m_axi_mm2s_rready(axi_datamover_0_M_AXI_MM2S_RREADY),
        .m_axi_mm2s_rresp(axi_datamover_0_M_AXI_MM2S_RRESP),
        .m_axi_mm2s_rvalid(axi_datamover_0_M_AXI_MM2S_RVALID),
        .m_axi_s2mm_aclk(clk_wiz_0_clk_out1),
        .m_axi_s2mm_aresetn(rst_ps8_0_99M_peripheral_aresetn),
        .m_axi_s2mm_awaddr(axi_datamover_0_M_AXI_S2MM_AWADDR),
        .m_axi_s2mm_awburst(axi_datamover_0_M_AXI_S2MM_AWBURST),
        .m_axi_s2mm_awcache(axi_datamover_0_M_AXI_S2MM_AWCACHE),
        .m_axi_s2mm_awid(axi_datamover_0_M_AXI_S2MM_AWID),
        .m_axi_s2mm_awlen(axi_datamover_0_M_AXI_S2MM_AWLEN),
        .m_axi_s2mm_awprot(axi_datamover_0_M_AXI_S2MM_AWPROT),
        .m_axi_s2mm_awready(axi_datamover_0_M_AXI_S2MM_AWREADY),
        .m_axi_s2mm_awsize(axi_datamover_0_M_AXI_S2MM_AWSIZE),
        .m_axi_s2mm_awuser(axi_datamover_0_M_AXI_S2MM_AWUSER),
        .m_axi_s2mm_awvalid(axi_datamover_0_M_AXI_S2MM_AWVALID),
        .m_axi_s2mm_bready(axi_datamover_0_M_AXI_S2MM_BREADY),
        .m_axi_s2mm_bresp(axi_datamover_0_M_AXI_S2MM_BRESP),
        .m_axi_s2mm_bvalid(axi_datamover_0_M_AXI_S2MM_BVALID),
        .m_axi_s2mm_wdata(axi_datamover_0_M_AXI_S2MM_WDATA),
        .m_axi_s2mm_wlast(axi_datamover_0_M_AXI_S2MM_WLAST),
        .m_axi_s2mm_wready(axi_datamover_0_M_AXI_S2MM_WREADY),
        .m_axi_s2mm_wstrb(axi_datamover_0_M_AXI_S2MM_WSTRB),
        .m_axi_s2mm_wvalid(axi_datamover_0_M_AXI_S2MM_WVALID),
        .m_axis_mm2s_cmdsts_aclk(clk_wiz_0_clk_out1),
        .m_axis_mm2s_cmdsts_aresetn(rst_ps8_0_99M_peripheral_aresetn),
        .m_axis_mm2s_sts_tdata(axi_datamover_0_M_AXIS_MM2S_STS_TDATA),
        .m_axis_mm2s_sts_tready(axi_datamover_0_M_AXIS_MM2S_STS_TREADY),
        .m_axis_mm2s_sts_tvalid(axi_datamover_0_M_AXIS_MM2S_STS_TVALID),
        .m_axis_mm2s_tdata(axi_datamover_0_M_AXIS_MM2S_TDATA),
        .m_axis_mm2s_tlast(axi_datamover_0_M_AXIS_MM2S_TLAST),
        .m_axis_mm2s_tready(axi_datamover_0_M_AXIS_MM2S_TREADY),
        .m_axis_mm2s_tvalid(axi_datamover_0_M_AXIS_MM2S_TVALID),
        .m_axis_s2mm_cmdsts_aresetn(rst_ps8_0_99M_peripheral_aresetn),
        .m_axis_s2mm_cmdsts_awclk(clk_wiz_0_clk_out1),
        .m_axis_s2mm_sts_tdata(axi_datamover_0_M_AXIS_S2MM_STS_TDATA),
        .m_axis_s2mm_sts_tready(axi_datamover_0_M_AXIS_S2MM_STS_TREADY),
        .m_axis_s2mm_sts_tvalid(axi_datamover_0_M_AXIS_S2MM_STS_TVALID),
        .s_axis_mm2s_cmd_tdata(gemm_top_l2_0_mm2s_cmd_TDATA),
        .s_axis_mm2s_cmd_tready(gemm_top_l2_0_mm2s_cmd_TREADY),
        .s_axis_mm2s_cmd_tvalid(gemm_top_l2_0_mm2s_cmd_TVALID),
        .s_axis_s2mm_cmd_tdata(gemm_top_l2_0_s2mm_cmd_TDATA),
        .s_axis_s2mm_cmd_tready(gemm_top_l2_0_s2mm_cmd_TREADY),
        .s_axis_s2mm_cmd_tvalid(gemm_top_l2_0_s2mm_cmd_TVALID),
        .s_axis_s2mm_tdata(gemm_top_l2_0_s2mm_TDATA),
        .s_axis_s2mm_tkeep(gemm_top_l2_0_s2mm_TKEEP),
        .s_axis_s2mm_tlast(gemm_top_l2_0_s2mm_TLAST),
        .s_axis_s2mm_tready(gemm_top_l2_0_s2mm_TREADY),
        .s_axis_s2mm_tvalid(gemm_top_l2_0_s2mm_TVALID));
  gemm_system_axi_datamover_b0_0 axi_datamover_b0
       (.m_axi_mm2s_aclk(clk_wiz_0_clk_out1),
        .m_axi_mm2s_araddr(axi_datamover_b0_M_AXI_MM2S_ARADDR),
        .m_axi_mm2s_arburst(axi_datamover_b0_M_AXI_MM2S_ARBURST),
        .m_axi_mm2s_arcache(axi_datamover_b0_M_AXI_MM2S_ARCACHE),
        .m_axi_mm2s_aresetn(rst_ps8_0_99M_peripheral_aresetn),
        .m_axi_mm2s_arid(axi_datamover_b0_M_AXI_MM2S_ARID),
        .m_axi_mm2s_arlen(axi_datamover_b0_M_AXI_MM2S_ARLEN),
        .m_axi_mm2s_arprot(axi_datamover_b0_M_AXI_MM2S_ARPROT),
        .m_axi_mm2s_arready(axi_datamover_b0_M_AXI_MM2S_ARREADY),
        .m_axi_mm2s_arsize(axi_datamover_b0_M_AXI_MM2S_ARSIZE),
        .m_axi_mm2s_aruser(axi_datamover_b0_M_AXI_MM2S_ARUSER),
        .m_axi_mm2s_arvalid(axi_datamover_b0_M_AXI_MM2S_ARVALID),
        .m_axi_mm2s_rdata(axi_datamover_b0_M_AXI_MM2S_RDATA),
        .m_axi_mm2s_rlast(axi_datamover_b0_M_AXI_MM2S_RLAST),
        .m_axi_mm2s_rready(axi_datamover_b0_M_AXI_MM2S_RREADY),
        .m_axi_mm2s_rresp(axi_datamover_b0_M_AXI_MM2S_RRESP),
        .m_axi_mm2s_rvalid(axi_datamover_b0_M_AXI_MM2S_RVALID),
        .m_axis_mm2s_cmdsts_aclk(clk_wiz_0_clk_out1),
        .m_axis_mm2s_cmdsts_aresetn(rst_ps8_0_99M_peripheral_aresetn),
        .m_axis_mm2s_sts_tdata(axi_datamover_b0_M_AXIS_MM2S_STS_TDATA),
        .m_axis_mm2s_sts_tready(axi_datamover_b0_M_AXIS_MM2S_STS_TREADY),
        .m_axis_mm2s_sts_tvalid(axi_datamover_b0_M_AXIS_MM2S_STS_TVALID),
        .m_axis_mm2s_tdata(axi_datamover_b0_M_AXIS_MM2S_TDATA),
        .m_axis_mm2s_tlast(axi_datamover_b0_M_AXIS_MM2S_TLAST),
        .m_axis_mm2s_tready(axi_datamover_b0_M_AXIS_MM2S_TREADY),
        .m_axis_mm2s_tvalid(axi_datamover_b0_M_AXIS_MM2S_TVALID),
        .s_axis_mm2s_cmd_tdata(gemm_top_l2_0_mm2s_b0_cmd_TDATA),
        .s_axis_mm2s_cmd_tready(gemm_top_l2_0_mm2s_b0_cmd_TREADY),
        .s_axis_mm2s_cmd_tvalid(gemm_top_l2_0_mm2s_b0_cmd_TVALID));
  gemm_system_axi_datamover_b1_0 axi_datamover_b1
       (.m_axi_mm2s_aclk(clk_wiz_0_clk_out1),
        .m_axi_mm2s_araddr(axi_datamover_b1_M_AXI_MM2S_ARADDR),
        .m_axi_mm2s_arburst(axi_datamover_b1_M_AXI_MM2S_ARBURST),
        .m_axi_mm2s_arcache(axi_datamover_b1_M_AXI_MM2S_ARCACHE),
        .m_axi_mm2s_aresetn(rst_ps8_0_99M_peripheral_aresetn),
        .m_axi_mm2s_arid(axi_datamover_b1_M_AXI_MM2S_ARID),
        .m_axi_mm2s_arlen(axi_datamover_b1_M_AXI_MM2S_ARLEN),
        .m_axi_mm2s_arprot(axi_datamover_b1_M_AXI_MM2S_ARPROT),
        .m_axi_mm2s_arready(axi_datamover_b1_M_AXI_MM2S_ARREADY),
        .m_axi_mm2s_arsize(axi_datamover_b1_M_AXI_MM2S_ARSIZE),
        .m_axi_mm2s_aruser(axi_datamover_b1_M_AXI_MM2S_ARUSER),
        .m_axi_mm2s_arvalid(axi_datamover_b1_M_AXI_MM2S_ARVALID),
        .m_axi_mm2s_rdata(axi_datamover_b1_M_AXI_MM2S_RDATA),
        .m_axi_mm2s_rlast(axi_datamover_b1_M_AXI_MM2S_RLAST),
        .m_axi_mm2s_rready(axi_datamover_b1_M_AXI_MM2S_RREADY),
        .m_axi_mm2s_rresp(axi_datamover_b1_M_AXI_MM2S_RRESP),
        .m_axi_mm2s_rvalid(axi_datamover_b1_M_AXI_MM2S_RVALID),
        .m_axis_mm2s_cmdsts_aclk(clk_wiz_0_clk_out1),
        .m_axis_mm2s_cmdsts_aresetn(rst_ps8_0_99M_peripheral_aresetn),
        .m_axis_mm2s_sts_tdata(axi_datamover_b1_M_AXIS_MM2S_STS_TDATA),
        .m_axis_mm2s_sts_tready(axi_datamover_b1_M_AXIS_MM2S_STS_TREADY),
        .m_axis_mm2s_sts_tvalid(axi_datamover_b1_M_AXIS_MM2S_STS_TVALID),
        .m_axis_mm2s_tdata(axi_datamover_b1_M_AXIS_MM2S_TDATA),
        .m_axis_mm2s_tlast(axi_datamover_b1_M_AXIS_MM2S_TLAST),
        .m_axis_mm2s_tready(axi_datamover_b1_M_AXIS_MM2S_TREADY),
        .m_axis_mm2s_tvalid(axi_datamover_b1_M_AXIS_MM2S_TVALID),
        .s_axis_mm2s_cmd_tdata(gemm_top_l2_0_mm2s_b1_cmd_TDATA),
        .s_axis_mm2s_cmd_tready(gemm_top_l2_0_mm2s_b1_cmd_TREADY),
        .s_axis_mm2s_cmd_tvalid(gemm_top_l2_0_mm2s_b1_cmd_TVALID));
  gemm_system_axi_datamover_b2_0 axi_datamover_b2
       (.m_axi_mm2s_aclk(clk_wiz_0_clk_out1),
        .m_axi_mm2s_araddr(axi_datamover_b2_M_AXI_MM2S_ARADDR),
        .m_axi_mm2s_arburst(axi_datamover_b2_M_AXI_MM2S_ARBURST),
        .m_axi_mm2s_arcache(axi_datamover_b2_M_AXI_MM2S_ARCACHE),
        .m_axi_mm2s_aresetn(rst_ps8_0_99M_peripheral_aresetn),
        .m_axi_mm2s_arid(axi_datamover_b2_M_AXI_MM2S_ARID),
        .m_axi_mm2s_arlen(axi_datamover_b2_M_AXI_MM2S_ARLEN),
        .m_axi_mm2s_arprot(axi_datamover_b2_M_AXI_MM2S_ARPROT),
        .m_axi_mm2s_arready(axi_datamover_b2_M_AXI_MM2S_ARREADY),
        .m_axi_mm2s_arsize(axi_datamover_b2_M_AXI_MM2S_ARSIZE),
        .m_axi_mm2s_aruser(axi_datamover_b2_M_AXI_MM2S_ARUSER),
        .m_axi_mm2s_arvalid(axi_datamover_b2_M_AXI_MM2S_ARVALID),
        .m_axi_mm2s_rdata(axi_datamover_b2_M_AXI_MM2S_RDATA),
        .m_axi_mm2s_rlast(axi_datamover_b2_M_AXI_MM2S_RLAST),
        .m_axi_mm2s_rready(axi_datamover_b2_M_AXI_MM2S_RREADY),
        .m_axi_mm2s_rresp(axi_datamover_b2_M_AXI_MM2S_RRESP),
        .m_axi_mm2s_rvalid(axi_datamover_b2_M_AXI_MM2S_RVALID),
        .m_axis_mm2s_cmdsts_aclk(clk_wiz_0_clk_out1),
        .m_axis_mm2s_cmdsts_aresetn(rst_ps8_0_99M_peripheral_aresetn),
        .m_axis_mm2s_sts_tdata(axi_datamover_b2_M_AXIS_MM2S_STS_TDATA),
        .m_axis_mm2s_sts_tready(axi_datamover_b2_M_AXIS_MM2S_STS_TREADY),
        .m_axis_mm2s_sts_tvalid(axi_datamover_b2_M_AXIS_MM2S_STS_TVALID),
        .m_axis_mm2s_tdata(axi_datamover_b2_M_AXIS_MM2S_TDATA),
        .m_axis_mm2s_tlast(axi_datamover_b2_M_AXIS_MM2S_TLAST),
        .m_axis_mm2s_tready(axi_datamover_b2_M_AXIS_MM2S_TREADY),
        .m_axis_mm2s_tvalid(axi_datamover_b2_M_AXIS_MM2S_TVALID),
        .s_axis_mm2s_cmd_tdata(gemm_top_l2_0_mm2s_b2_cmd_TDATA),
        .s_axis_mm2s_cmd_tready(gemm_top_l2_0_mm2s_b2_cmd_TREADY),
        .s_axis_mm2s_cmd_tvalid(gemm_top_l2_0_mm2s_b2_cmd_TVALID));
  gemm_system_axi_datamover_b3_0 axi_datamover_b3
       (.m_axi_mm2s_aclk(clk_wiz_0_clk_out1),
        .m_axi_mm2s_araddr(axi_datamover_b3_M_AXI_MM2S_ARADDR),
        .m_axi_mm2s_arburst(axi_datamover_b3_M_AXI_MM2S_ARBURST),
        .m_axi_mm2s_arcache(axi_datamover_b3_M_AXI_MM2S_ARCACHE),
        .m_axi_mm2s_aresetn(rst_ps8_0_99M_peripheral_aresetn),
        .m_axi_mm2s_arid(axi_datamover_b3_M_AXI_MM2S_ARID),
        .m_axi_mm2s_arlen(axi_datamover_b3_M_AXI_MM2S_ARLEN),
        .m_axi_mm2s_arprot(axi_datamover_b3_M_AXI_MM2S_ARPROT),
        .m_axi_mm2s_arready(axi_datamover_b3_M_AXI_MM2S_ARREADY),
        .m_axi_mm2s_arsize(axi_datamover_b3_M_AXI_MM2S_ARSIZE),
        .m_axi_mm2s_aruser(axi_datamover_b3_M_AXI_MM2S_ARUSER),
        .m_axi_mm2s_arvalid(axi_datamover_b3_M_AXI_MM2S_ARVALID),
        .m_axi_mm2s_rdata(axi_datamover_b3_M_AXI_MM2S_RDATA),
        .m_axi_mm2s_rlast(axi_datamover_b3_M_AXI_MM2S_RLAST),
        .m_axi_mm2s_rready(axi_datamover_b3_M_AXI_MM2S_RREADY),
        .m_axi_mm2s_rresp(axi_datamover_b3_M_AXI_MM2S_RRESP),
        .m_axi_mm2s_rvalid(axi_datamover_b3_M_AXI_MM2S_RVALID),
        .m_axis_mm2s_cmdsts_aclk(clk_wiz_0_clk_out1),
        .m_axis_mm2s_cmdsts_aresetn(rst_ps8_0_99M_peripheral_aresetn),
        .m_axis_mm2s_sts_tdata(axi_datamover_b3_M_AXIS_MM2S_STS_TDATA),
        .m_axis_mm2s_sts_tready(axi_datamover_b3_M_AXIS_MM2S_STS_TREADY),
        .m_axis_mm2s_sts_tvalid(axi_datamover_b3_M_AXIS_MM2S_STS_TVALID),
        .m_axis_mm2s_tdata(axi_datamover_b3_M_AXIS_MM2S_TDATA),
        .m_axis_mm2s_tlast(axi_datamover_b3_M_AXIS_MM2S_TLAST),
        .m_axis_mm2s_tready(axi_datamover_b3_M_AXIS_MM2S_TREADY),
        .m_axis_mm2s_tvalid(axi_datamover_b3_M_AXIS_MM2S_TVALID),
        .s_axis_mm2s_cmd_tdata(gemm_top_l2_0_mm2s_b3_cmd_TDATA),
        .s_axis_mm2s_cmd_tready(gemm_top_l2_0_mm2s_b3_cmd_TREADY),
        .s_axis_mm2s_cmd_tvalid(gemm_top_l2_0_mm2s_b3_cmd_TVALID));
  gemm_system_axi_smc_0 axi_smc
       (.M00_AXI_araddr(axi_smc_M00_AXI_ARADDR),
        .M00_AXI_arprot(axi_smc_M00_AXI_ARPROT),
        .M00_AXI_arready(axi_smc_M00_AXI_ARREADY),
        .M00_AXI_arvalid(axi_smc_M00_AXI_ARVALID),
        .M00_AXI_awaddr(axi_smc_M00_AXI_AWADDR),
        .M00_AXI_awprot(axi_smc_M00_AXI_AWPROT),
        .M00_AXI_awready(axi_smc_M00_AXI_AWREADY),
        .M00_AXI_awvalid(axi_smc_M00_AXI_AWVALID),
        .M00_AXI_bready(axi_smc_M00_AXI_BREADY),
        .M00_AXI_bresp(axi_smc_M00_AXI_BRESP),
        .M00_AXI_bvalid(axi_smc_M00_AXI_BVALID),
        .M00_AXI_rdata(axi_smc_M00_AXI_RDATA),
        .M00_AXI_rready(axi_smc_M00_AXI_RREADY),
        .M00_AXI_rresp(axi_smc_M00_AXI_RRESP),
        .M00_AXI_rvalid(axi_smc_M00_AXI_RVALID),
        .M00_AXI_wdata(axi_smc_M00_AXI_WDATA),
        .M00_AXI_wready(axi_smc_M00_AXI_WREADY),
        .M00_AXI_wstrb(axi_smc_M00_AXI_WSTRB),
        .M00_AXI_wvalid(axi_smc_M00_AXI_WVALID),
        .S00_AXI_araddr(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARADDR),
        .S00_AXI_arburst(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARBURST),
        .S00_AXI_arcache(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARCACHE),
        .S00_AXI_arid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARID),
        .S00_AXI_arlen(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARLEN),
        .S00_AXI_arlock(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARLOCK),
        .S00_AXI_arprot(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARPROT),
        .S00_AXI_arqos(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARQOS),
        .S00_AXI_arready(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARREADY),
        .S00_AXI_arsize(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARSIZE),
        .S00_AXI_aruser(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARUSER),
        .S00_AXI_arvalid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARVALID),
        .S00_AXI_awaddr(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWADDR),
        .S00_AXI_awburst(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWBURST),
        .S00_AXI_awcache(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWCACHE),
        .S00_AXI_awid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWID),
        .S00_AXI_awlen(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWLEN),
        .S00_AXI_awlock(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWLOCK),
        .S00_AXI_awprot(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWPROT),
        .S00_AXI_awqos(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWQOS),
        .S00_AXI_awready(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWREADY),
        .S00_AXI_awsize(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWSIZE),
        .S00_AXI_awuser(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWUSER),
        .S00_AXI_awvalid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWVALID),
        .S00_AXI_bid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_BID),
        .S00_AXI_bready(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_BREADY),
        .S00_AXI_bresp(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_BRESP),
        .S00_AXI_bvalid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_BVALID),
        .S00_AXI_rdata(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RDATA),
        .S00_AXI_rid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RID),
        .S00_AXI_rlast(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RLAST),
        .S00_AXI_rready(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RREADY),
        .S00_AXI_rresp(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RRESP),
        .S00_AXI_rvalid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RVALID),
        .S00_AXI_wdata(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_WDATA),
        .S00_AXI_wlast(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_WLAST),
        .S00_AXI_wready(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_WREADY),
        .S00_AXI_wstrb(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_WSTRB),
        .S00_AXI_wvalid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_WVALID),
        .aclk(clk_wiz_0_clk_out1),
        .aresetn(rst_ps8_0_99M_interconnect_aresetn));
  gemm_system_clk_wiz_0_0 clk_wiz_0
       (.clk_in1(zynq_ultra_ps_e_0_pl_clk0),
        .clk_out1(clk_wiz_0_clk_out1),
        .locked(clk_wiz_0_locked));
  gemm_system_gemm_l2_axi_lite_regs_0_0 gemm_l2_axi_lite_regs_0
       (.S_AXI_ACLK(clk_wiz_0_clk_out1),
        .S_AXI_ARADDR(axi_smc_M00_AXI_ARADDR),
        .S_AXI_ARESETN(rst_ps8_0_99M_peripheral_aresetn),
        .S_AXI_ARPROT(axi_smc_M00_AXI_ARPROT),
        .S_AXI_ARREADY(axi_smc_M00_AXI_ARREADY),
        .S_AXI_ARVALID(axi_smc_M00_AXI_ARVALID),
        .S_AXI_AWADDR(axi_smc_M00_AXI_AWADDR),
        .S_AXI_AWPROT(axi_smc_M00_AXI_AWPROT),
        .S_AXI_AWREADY(axi_smc_M00_AXI_AWREADY),
        .S_AXI_AWVALID(axi_smc_M00_AXI_AWVALID),
        .S_AXI_BREADY(axi_smc_M00_AXI_BREADY),
        .S_AXI_BRESP(axi_smc_M00_AXI_BRESP),
        .S_AXI_BVALID(axi_smc_M00_AXI_BVALID),
        .S_AXI_RDATA(axi_smc_M00_AXI_RDATA),
        .S_AXI_RREADY(axi_smc_M00_AXI_RREADY),
        .S_AXI_RRESP(axi_smc_M00_AXI_RRESP),
        .S_AXI_RVALID(axi_smc_M00_AXI_RVALID),
        .S_AXI_WDATA(axi_smc_M00_AXI_WDATA),
        .S_AXI_WREADY(axi_smc_M00_AXI_WREADY),
        .S_AXI_WSTRB(axi_smc_M00_AXI_WSTRB),
        .S_AXI_WVALID(axi_smc_M00_AXI_WVALID),
        .busy_i(gemm_top_l2_0_busy_o1),
        .cfg_b_packed_o(gemm_l2_axi_lite_regs_0_cfg_b_packed_o),
        .cfg_b_striped_o(gemm_l2_axi_lite_regs_0_cfg_b_striped_o),
        .cfg_base_a_o(gemm_l2_axi_lite_regs_0_cfg_base_a_o1),
        .cfg_base_b1_o(gemm_l2_axi_lite_regs_0_cfg_base_b1_o),
        .cfg_base_b2_o(gemm_l2_axi_lite_regs_0_cfg_base_b2_o),
        .cfg_base_b3_o(gemm_l2_axi_lite_regs_0_cfg_base_b3_o),
        .cfg_base_b_o(gemm_l2_axi_lite_regs_0_cfg_base_b_o1),
        .cfg_base_c32_o(gemm_l2_axi_lite_regs_0_cfg_base_c32_o),
        .cfg_base_c_o(gemm_l2_axi_lite_regs_0_cfg_base_c_o1),
        .cfg_base_param_o(gemm_l2_axi_lite_regs_0_cfg_base_param_o),
        .cfg_gemv_mode_o(gemm_l2_axi_lite_regs_0_cfg_gemv_mode_o),
        .cfg_k_dim_o(gemm_l2_axi_lite_regs_0_cfg_k_dim_o1),
        .cfg_k_total_o(gemm_l2_axi_lite_regs_0_cfg_k_total_o1),
        .cfg_lda_o(gemm_l2_axi_lite_regs_0_cfg_lda_o),
        .cfg_ldb_o(gemm_l2_axi_lite_regs_0_cfg_ldb_o),
        .cfg_ldc32_o(gemm_l2_axi_lite_regs_0_cfg_ldc32_o),
        .cfg_ldc_o(gemm_l2_axi_lite_regs_0_cfg_ldc_o),
        .cfg_m_total_o(gemm_l2_axi_lite_regs_0_cfg_m_total_o1),
        .cfg_n_total_o(gemm_l2_axi_lite_regs_0_cfg_n_total_o1),
        .cfg_out_mode_o(gemm_l2_axi_lite_regs_0_cfg_out_mode_o),
        .cfg_sat_sym_o(gemm_l2_axi_lite_regs_0_cfg_sat_sym_o),
        .done_i(gemm_top_l2_0_done_o1),
        .err_i(gemm_top_l2_0_err_o),
        .irq_o(gemm_l2_axi_lite_regs_0_irq),
        .perf_cyc_busy_i(gemm_top_l2_0_perf_cyc_busy_o),
        .perf_cyc_core_run_i(gemm_top_l2_0_perf_cyc_core_run_o),
        .perf_cyc_drain_i(gemm_top_l2_0_perf_cyc_drain_o),
        .perf_cyc_fetch_b_i(gemm_top_l2_0_perf_cyc_fetch_b_o),
        .perf_cyc_wait_gbuf_i(gemm_top_l2_0_perf_cyc_wait_gbuf_o),
        .sat_row_mask_i(gemm_top_l2_0_sat_row_mask_o),
        .sat_status_i(gemm_top_l2_0_sat_status_o),
        .start_o(gemm_l2_axi_lite_regs_0_start_o1));
  gemm_system_gemm_top_l2_0_0 gemm_top_l2_0
       (.CLK_i(clk_wiz_0_clk_out1),
        .RST_i(rst_ps8_0_99M_peripheral_aresetn),
        .busy_o(gemm_top_l2_0_busy_o1),
        .cfg_b_packed_i(gemm_l2_axi_lite_regs_0_cfg_b_packed_o),
        .cfg_b_striped_i(gemm_l2_axi_lite_regs_0_cfg_b_striped_o),
        .cfg_base_a_i(gemm_l2_axi_lite_regs_0_cfg_base_a_o1),
        .cfg_base_b1_i(gemm_l2_axi_lite_regs_0_cfg_base_b1_o),
        .cfg_base_b2_i(gemm_l2_axi_lite_regs_0_cfg_base_b2_o),
        .cfg_base_b3_i(gemm_l2_axi_lite_regs_0_cfg_base_b3_o),
        .cfg_base_b_i(gemm_l2_axi_lite_regs_0_cfg_base_b_o1),
        .cfg_base_c32_i(gemm_l2_axi_lite_regs_0_cfg_base_c32_o),
        .cfg_base_c_i(gemm_l2_axi_lite_regs_0_cfg_base_c_o1),
        .cfg_base_param_i(gemm_l2_axi_lite_regs_0_cfg_base_param_o),
        .cfg_gemv_mode_i(gemm_l2_axi_lite_regs_0_cfg_gemv_mode_o),
        .cfg_k_dim_i(gemm_l2_axi_lite_regs_0_cfg_k_dim_o1),
        .cfg_k_total_i(gemm_l2_axi_lite_regs_0_cfg_k_total_o1),
        .cfg_lda_i(gemm_l2_axi_lite_regs_0_cfg_lda_o),
        .cfg_ldb_i(gemm_l2_axi_lite_regs_0_cfg_ldb_o),
        .cfg_ldc32_i(gemm_l2_axi_lite_regs_0_cfg_ldc32_o),
        .cfg_ldc_i(gemm_l2_axi_lite_regs_0_cfg_ldc_o),
        .cfg_m_total_i(gemm_l2_axi_lite_regs_0_cfg_m_total_o1),
        .cfg_n_total_i(gemm_l2_axi_lite_regs_0_cfg_n_total_o1),
        .cfg_out_mode_i(gemm_l2_axi_lite_regs_0_cfg_out_mode_o),
        .cfg_sat_sym_i(gemm_l2_axi_lite_regs_0_cfg_sat_sym_o),
        .done_o(gemm_top_l2_0_done_o1),
        .err_o(gemm_top_l2_0_err_o),
        .mm2s_b0_cmd_tdata(gemm_top_l2_0_mm2s_b0_cmd_TDATA),
        .mm2s_b0_cmd_tready(gemm_top_l2_0_mm2s_b0_cmd_TREADY),
        .mm2s_b0_cmd_tvalid(gemm_top_l2_0_mm2s_b0_cmd_TVALID),
        .mm2s_b0_sts_tdata(axi_datamover_b0_M_AXIS_MM2S_STS_TDATA),
        .mm2s_b0_sts_tready(axi_datamover_b0_M_AXIS_MM2S_STS_TREADY),
        .mm2s_b0_sts_tvalid(axi_datamover_b0_M_AXIS_MM2S_STS_TVALID),
        .mm2s_b0_tdata(axi_datamover_b0_M_AXIS_MM2S_TDATA),
        .mm2s_b0_tlast(axi_datamover_b0_M_AXIS_MM2S_TLAST),
        .mm2s_b0_tready(axi_datamover_b0_M_AXIS_MM2S_TREADY),
        .mm2s_b0_tvalid(axi_datamover_b0_M_AXIS_MM2S_TVALID),
        .mm2s_b1_cmd_tdata(gemm_top_l2_0_mm2s_b1_cmd_TDATA),
        .mm2s_b1_cmd_tready(gemm_top_l2_0_mm2s_b1_cmd_TREADY),
        .mm2s_b1_cmd_tvalid(gemm_top_l2_0_mm2s_b1_cmd_TVALID),
        .mm2s_b1_sts_tdata(axi_datamover_b1_M_AXIS_MM2S_STS_TDATA),
        .mm2s_b1_sts_tready(axi_datamover_b1_M_AXIS_MM2S_STS_TREADY),
        .mm2s_b1_sts_tvalid(axi_datamover_b1_M_AXIS_MM2S_STS_TVALID),
        .mm2s_b1_tdata(axi_datamover_b1_M_AXIS_MM2S_TDATA),
        .mm2s_b1_tlast(axi_datamover_b1_M_AXIS_MM2S_TLAST),
        .mm2s_b1_tready(axi_datamover_b1_M_AXIS_MM2S_TREADY),
        .mm2s_b1_tvalid(axi_datamover_b1_M_AXIS_MM2S_TVALID),
        .mm2s_b2_cmd_tdata(gemm_top_l2_0_mm2s_b2_cmd_TDATA),
        .mm2s_b2_cmd_tready(gemm_top_l2_0_mm2s_b2_cmd_TREADY),
        .mm2s_b2_cmd_tvalid(gemm_top_l2_0_mm2s_b2_cmd_TVALID),
        .mm2s_b2_sts_tdata(axi_datamover_b2_M_AXIS_MM2S_STS_TDATA),
        .mm2s_b2_sts_tready(axi_datamover_b2_M_AXIS_MM2S_STS_TREADY),
        .mm2s_b2_sts_tvalid(axi_datamover_b2_M_AXIS_MM2S_STS_TVALID),
        .mm2s_b2_tdata(axi_datamover_b2_M_AXIS_MM2S_TDATA),
        .mm2s_b2_tlast(axi_datamover_b2_M_AXIS_MM2S_TLAST),
        .mm2s_b2_tready(axi_datamover_b2_M_AXIS_MM2S_TREADY),
        .mm2s_b2_tvalid(axi_datamover_b2_M_AXIS_MM2S_TVALID),
        .mm2s_b3_cmd_tdata(gemm_top_l2_0_mm2s_b3_cmd_TDATA),
        .mm2s_b3_cmd_tready(gemm_top_l2_0_mm2s_b3_cmd_TREADY),
        .mm2s_b3_cmd_tvalid(gemm_top_l2_0_mm2s_b3_cmd_TVALID),
        .mm2s_b3_sts_tdata(axi_datamover_b3_M_AXIS_MM2S_STS_TDATA),
        .mm2s_b3_sts_tready(axi_datamover_b3_M_AXIS_MM2S_STS_TREADY),
        .mm2s_b3_sts_tvalid(axi_datamover_b3_M_AXIS_MM2S_STS_TVALID),
        .mm2s_b3_tdata(axi_datamover_b3_M_AXIS_MM2S_TDATA),
        .mm2s_b3_tlast(axi_datamover_b3_M_AXIS_MM2S_TLAST),
        .mm2s_b3_tready(axi_datamover_b3_M_AXIS_MM2S_TREADY),
        .mm2s_b3_tvalid(axi_datamover_b3_M_AXIS_MM2S_TVALID),
        .mm2s_cmd_tdata(gemm_top_l2_0_mm2s_cmd_TDATA),
        .mm2s_cmd_tready(gemm_top_l2_0_mm2s_cmd_TREADY),
        .mm2s_cmd_tvalid(gemm_top_l2_0_mm2s_cmd_TVALID),
        .mm2s_sts_tdata(axi_datamover_0_M_AXIS_MM2S_STS_TDATA),
        .mm2s_sts_tready(axi_datamover_0_M_AXIS_MM2S_STS_TREADY),
        .mm2s_sts_tvalid(axi_datamover_0_M_AXIS_MM2S_STS_TVALID),
        .mm2s_tdata(axi_datamover_0_M_AXIS_MM2S_TDATA),
        .mm2s_tlast(axi_datamover_0_M_AXIS_MM2S_TLAST),
        .mm2s_tready(axi_datamover_0_M_AXIS_MM2S_TREADY),
        .mm2s_tvalid(axi_datamover_0_M_AXIS_MM2S_TVALID),
        .perf_cyc_busy_o(gemm_top_l2_0_perf_cyc_busy_o),
        .perf_cyc_core_run_o(gemm_top_l2_0_perf_cyc_core_run_o),
        .perf_cyc_drain_o(gemm_top_l2_0_perf_cyc_drain_o),
        .perf_cyc_fetch_b_o(gemm_top_l2_0_perf_cyc_fetch_b_o),
        .perf_cyc_wait_gbuf_o(gemm_top_l2_0_perf_cyc_wait_gbuf_o),
        .s2mm_cmd_tdata(gemm_top_l2_0_s2mm_cmd_TDATA),
        .s2mm_cmd_tready(gemm_top_l2_0_s2mm_cmd_TREADY),
        .s2mm_cmd_tvalid(gemm_top_l2_0_s2mm_cmd_TVALID),
        .s2mm_sts_tdata(axi_datamover_0_M_AXIS_S2MM_STS_TDATA),
        .s2mm_sts_tready(axi_datamover_0_M_AXIS_S2MM_STS_TREADY),
        .s2mm_sts_tvalid(axi_datamover_0_M_AXIS_S2MM_STS_TVALID),
        .s2mm_tdata(gemm_top_l2_0_s2mm_TDATA),
        .s2mm_tkeep(gemm_top_l2_0_s2mm_TKEEP),
        .s2mm_tlast(gemm_top_l2_0_s2mm_TLAST),
        .s2mm_tready(gemm_top_l2_0_s2mm_TREADY),
        .s2mm_tvalid(gemm_top_l2_0_s2mm_TVALID),
        .sat_row_mask_o(gemm_top_l2_0_sat_row_mask_o),
        .sat_status_o(gemm_top_l2_0_sat_status_o),
        .start_i(gemm_l2_axi_lite_regs_0_start_o1));
  gemm_system_rst_ps8_0_99M_0 rst_ps8_0_99M
       (.aux_reset_in(1'b1),
        .dcm_locked(clk_wiz_0_locked),
        .ext_reset_in(zynq_ultra_ps_e_0_pl_resetn0),
        .interconnect_aresetn(rst_ps8_0_99M_interconnect_aresetn),
        .mb_debug_sys_rst(1'b0),
        .peripheral_aresetn(rst_ps8_0_99M_peripheral_aresetn),
        .slowest_sync_clk(clk_wiz_0_clk_out1));
  gemm_system_smartconnect_0_0 smartconnect_0
       (.M00_AXI_araddr(smartconnect_0_M00_AXI_ARADDR),
        .M00_AXI_arburst(smartconnect_0_M00_AXI_ARBURST),
        .M00_AXI_arcache(smartconnect_0_M00_AXI_ARCACHE),
        .M00_AXI_arlen(smartconnect_0_M00_AXI_ARLEN),
        .M00_AXI_arlock(smartconnect_0_M00_AXI_ARLOCK),
        .M00_AXI_arprot(smartconnect_0_M00_AXI_ARPROT),
        .M00_AXI_arqos(smartconnect_0_M00_AXI_ARQOS),
        .M00_AXI_arready(smartconnect_0_M00_AXI_ARREADY),
        .M00_AXI_arsize(smartconnect_0_M00_AXI_ARSIZE),
        .M00_AXI_aruser(smartconnect_0_M00_AXI_ARUSER),
        .M00_AXI_arvalid(smartconnect_0_M00_AXI_ARVALID),
        .M00_AXI_awaddr(smartconnect_0_M00_AXI_AWADDR),
        .M00_AXI_awburst(smartconnect_0_M00_AXI_AWBURST),
        .M00_AXI_awcache(smartconnect_0_M00_AXI_AWCACHE),
        .M00_AXI_awlen(smartconnect_0_M00_AXI_AWLEN),
        .M00_AXI_awlock(smartconnect_0_M00_AXI_AWLOCK),
        .M00_AXI_awprot(smartconnect_0_M00_AXI_AWPROT),
        .M00_AXI_awqos(smartconnect_0_M00_AXI_AWQOS),
        .M00_AXI_awready(smartconnect_0_M00_AXI_AWREADY),
        .M00_AXI_awsize(smartconnect_0_M00_AXI_AWSIZE),
        .M00_AXI_awuser(smartconnect_0_M00_AXI_AWUSER),
        .M00_AXI_awvalid(smartconnect_0_M00_AXI_AWVALID),
        .M00_AXI_bready(smartconnect_0_M00_AXI_BREADY),
        .M00_AXI_bresp(smartconnect_0_M00_AXI_BRESP),
        .M00_AXI_bvalid(smartconnect_0_M00_AXI_BVALID),
        .M00_AXI_rdata(smartconnect_0_M00_AXI_RDATA),
        .M00_AXI_rlast(smartconnect_0_M00_AXI_RLAST),
        .M00_AXI_rready(smartconnect_0_M00_AXI_RREADY),
        .M00_AXI_rresp(smartconnect_0_M00_AXI_RRESP),
        .M00_AXI_rvalid(smartconnect_0_M00_AXI_RVALID),
        .M00_AXI_wdata(smartconnect_0_M00_AXI_WDATA),
        .M00_AXI_wlast(smartconnect_0_M00_AXI_WLAST),
        .M00_AXI_wready(smartconnect_0_M00_AXI_WREADY),
        .M00_AXI_wstrb(smartconnect_0_M00_AXI_WSTRB),
        .M00_AXI_wvalid(smartconnect_0_M00_AXI_WVALID),
        .S00_AXI_araddr(axi_datamover_0_M_AXI_MM2S_ARADDR),
        .S00_AXI_arburst(axi_datamover_0_M_AXI_MM2S_ARBURST),
        .S00_AXI_arcache(axi_datamover_0_M_AXI_MM2S_ARCACHE),
        .S00_AXI_arid(axi_datamover_0_M_AXI_MM2S_ARID),
        .S00_AXI_arlen(axi_datamover_0_M_AXI_MM2S_ARLEN),
        .S00_AXI_arlock(1'b0),
        .S00_AXI_arprot(axi_datamover_0_M_AXI_MM2S_ARPROT),
        .S00_AXI_arqos({1'b0,1'b0,1'b0,1'b0}),
        .S00_AXI_arready(axi_datamover_0_M_AXI_MM2S_ARREADY),
        .S00_AXI_arsize(axi_datamover_0_M_AXI_MM2S_ARSIZE),
        .S00_AXI_aruser(axi_datamover_0_M_AXI_MM2S_ARUSER),
        .S00_AXI_arvalid(axi_datamover_0_M_AXI_MM2S_ARVALID),
        .S00_AXI_rdata(axi_datamover_0_M_AXI_MM2S_RDATA),
        .S00_AXI_rlast(axi_datamover_0_M_AXI_MM2S_RLAST),
        .S00_AXI_rready(axi_datamover_0_M_AXI_MM2S_RREADY),
        .S00_AXI_rresp(axi_datamover_0_M_AXI_MM2S_RRESP),
        .S00_AXI_rvalid(axi_datamover_0_M_AXI_MM2S_RVALID),
        .S01_AXI_awaddr(axi_datamover_0_M_AXI_S2MM_AWADDR),
        .S01_AXI_awburst(axi_datamover_0_M_AXI_S2MM_AWBURST),
        .S01_AXI_awcache(axi_datamover_0_M_AXI_S2MM_AWCACHE),
        .S01_AXI_awid(axi_datamover_0_M_AXI_S2MM_AWID),
        .S01_AXI_awlen(axi_datamover_0_M_AXI_S2MM_AWLEN),
        .S01_AXI_awlock(1'b0),
        .S01_AXI_awprot(axi_datamover_0_M_AXI_S2MM_AWPROT),
        .S01_AXI_awqos({1'b0,1'b0,1'b0,1'b0}),
        .S01_AXI_awready(axi_datamover_0_M_AXI_S2MM_AWREADY),
        .S01_AXI_awsize(axi_datamover_0_M_AXI_S2MM_AWSIZE),
        .S01_AXI_awuser(axi_datamover_0_M_AXI_S2MM_AWUSER),
        .S01_AXI_awvalid(axi_datamover_0_M_AXI_S2MM_AWVALID),
        .S01_AXI_bready(axi_datamover_0_M_AXI_S2MM_BREADY),
        .S01_AXI_bresp(axi_datamover_0_M_AXI_S2MM_BRESP),
        .S01_AXI_bvalid(axi_datamover_0_M_AXI_S2MM_BVALID),
        .S01_AXI_wdata(axi_datamover_0_M_AXI_S2MM_WDATA),
        .S01_AXI_wlast(axi_datamover_0_M_AXI_S2MM_WLAST),
        .S01_AXI_wready(axi_datamover_0_M_AXI_S2MM_WREADY),
        .S01_AXI_wstrb(axi_datamover_0_M_AXI_S2MM_WSTRB),
        .S01_AXI_wvalid(axi_datamover_0_M_AXI_S2MM_WVALID),
        .aclk(clk_wiz_0_clk_out1),
        .aresetn(rst_ps8_0_99M_interconnect_aresetn));
  gemm_system_smartconnect_b0_0 smartconnect_b0
       (.M00_AXI_araddr(smartconnect_b0_M00_AXI_ARADDR),
        .M00_AXI_arburst(smartconnect_b0_M00_AXI_ARBURST),
        .M00_AXI_arcache(smartconnect_b0_M00_AXI_ARCACHE),
        .M00_AXI_arlen(smartconnect_b0_M00_AXI_ARLEN),
        .M00_AXI_arlock(smartconnect_b0_M00_AXI_ARLOCK),
        .M00_AXI_arprot(smartconnect_b0_M00_AXI_ARPROT),
        .M00_AXI_arqos(smartconnect_b0_M00_AXI_ARQOS),
        .M00_AXI_arready(smartconnect_b0_M00_AXI_ARREADY),
        .M00_AXI_arsize(smartconnect_b0_M00_AXI_ARSIZE),
        .M00_AXI_aruser(smartconnect_b0_M00_AXI_ARUSER),
        .M00_AXI_arvalid(smartconnect_b0_M00_AXI_ARVALID),
        .M00_AXI_rdata(smartconnect_b0_M00_AXI_RDATA),
        .M00_AXI_rlast(smartconnect_b0_M00_AXI_RLAST),
        .M00_AXI_rready(smartconnect_b0_M00_AXI_RREADY),
        .M00_AXI_rresp(smartconnect_b0_M00_AXI_RRESP),
        .M00_AXI_rvalid(smartconnect_b0_M00_AXI_RVALID),
        .S00_AXI_araddr(axi_datamover_b0_M_AXI_MM2S_ARADDR),
        .S00_AXI_arburst(axi_datamover_b0_M_AXI_MM2S_ARBURST),
        .S00_AXI_arcache(axi_datamover_b0_M_AXI_MM2S_ARCACHE),
        .S00_AXI_arid(axi_datamover_b0_M_AXI_MM2S_ARID),
        .S00_AXI_arlen(axi_datamover_b0_M_AXI_MM2S_ARLEN),
        .S00_AXI_arlock(1'b0),
        .S00_AXI_arprot(axi_datamover_b0_M_AXI_MM2S_ARPROT),
        .S00_AXI_arqos({1'b0,1'b0,1'b0,1'b0}),
        .S00_AXI_arready(axi_datamover_b0_M_AXI_MM2S_ARREADY),
        .S00_AXI_arsize(axi_datamover_b0_M_AXI_MM2S_ARSIZE),
        .S00_AXI_aruser(axi_datamover_b0_M_AXI_MM2S_ARUSER),
        .S00_AXI_arvalid(axi_datamover_b0_M_AXI_MM2S_ARVALID),
        .S00_AXI_rdata(axi_datamover_b0_M_AXI_MM2S_RDATA),
        .S00_AXI_rlast(axi_datamover_b0_M_AXI_MM2S_RLAST),
        .S00_AXI_rready(axi_datamover_b0_M_AXI_MM2S_RREADY),
        .S00_AXI_rresp(axi_datamover_b0_M_AXI_MM2S_RRESP),
        .S00_AXI_rvalid(axi_datamover_b0_M_AXI_MM2S_RVALID),
        .aclk(clk_wiz_0_clk_out1),
        .aresetn(rst_ps8_0_99M_interconnect_aresetn));
  gemm_system_smartconnect_b1_0 smartconnect_b1
       (.M00_AXI_araddr(smartconnect_b1_M00_AXI_ARADDR),
        .M00_AXI_arburst(smartconnect_b1_M00_AXI_ARBURST),
        .M00_AXI_arcache(smartconnect_b1_M00_AXI_ARCACHE),
        .M00_AXI_arlen(smartconnect_b1_M00_AXI_ARLEN),
        .M00_AXI_arlock(smartconnect_b1_M00_AXI_ARLOCK),
        .M00_AXI_arprot(smartconnect_b1_M00_AXI_ARPROT),
        .M00_AXI_arqos(smartconnect_b1_M00_AXI_ARQOS),
        .M00_AXI_arready(smartconnect_b1_M00_AXI_ARREADY),
        .M00_AXI_arsize(smartconnect_b1_M00_AXI_ARSIZE),
        .M00_AXI_aruser(smartconnect_b1_M00_AXI_ARUSER),
        .M00_AXI_arvalid(smartconnect_b1_M00_AXI_ARVALID),
        .M00_AXI_rdata(smartconnect_b1_M00_AXI_RDATA),
        .M00_AXI_rlast(smartconnect_b1_M00_AXI_RLAST),
        .M00_AXI_rready(smartconnect_b1_M00_AXI_RREADY),
        .M00_AXI_rresp(smartconnect_b1_M00_AXI_RRESP),
        .M00_AXI_rvalid(smartconnect_b1_M00_AXI_RVALID),
        .S00_AXI_araddr(axi_datamover_b1_M_AXI_MM2S_ARADDR),
        .S00_AXI_arburst(axi_datamover_b1_M_AXI_MM2S_ARBURST),
        .S00_AXI_arcache(axi_datamover_b1_M_AXI_MM2S_ARCACHE),
        .S00_AXI_arid(axi_datamover_b1_M_AXI_MM2S_ARID),
        .S00_AXI_arlen(axi_datamover_b1_M_AXI_MM2S_ARLEN),
        .S00_AXI_arlock(1'b0),
        .S00_AXI_arprot(axi_datamover_b1_M_AXI_MM2S_ARPROT),
        .S00_AXI_arqos({1'b0,1'b0,1'b0,1'b0}),
        .S00_AXI_arready(axi_datamover_b1_M_AXI_MM2S_ARREADY),
        .S00_AXI_arsize(axi_datamover_b1_M_AXI_MM2S_ARSIZE),
        .S00_AXI_aruser(axi_datamover_b1_M_AXI_MM2S_ARUSER),
        .S00_AXI_arvalid(axi_datamover_b1_M_AXI_MM2S_ARVALID),
        .S00_AXI_rdata(axi_datamover_b1_M_AXI_MM2S_RDATA),
        .S00_AXI_rlast(axi_datamover_b1_M_AXI_MM2S_RLAST),
        .S00_AXI_rready(axi_datamover_b1_M_AXI_MM2S_RREADY),
        .S00_AXI_rresp(axi_datamover_b1_M_AXI_MM2S_RRESP),
        .S00_AXI_rvalid(axi_datamover_b1_M_AXI_MM2S_RVALID),
        .aclk(clk_wiz_0_clk_out1),
        .aresetn(rst_ps8_0_99M_interconnect_aresetn));
  gemm_system_smartconnect_b2_0 smartconnect_b2
       (.M00_AXI_araddr(smartconnect_b2_M00_AXI_ARADDR),
        .M00_AXI_arburst(smartconnect_b2_M00_AXI_ARBURST),
        .M00_AXI_arcache(smartconnect_b2_M00_AXI_ARCACHE),
        .M00_AXI_arlen(smartconnect_b2_M00_AXI_ARLEN),
        .M00_AXI_arlock(smartconnect_b2_M00_AXI_ARLOCK),
        .M00_AXI_arprot(smartconnect_b2_M00_AXI_ARPROT),
        .M00_AXI_arqos(smartconnect_b2_M00_AXI_ARQOS),
        .M00_AXI_arready(smartconnect_b2_M00_AXI_ARREADY),
        .M00_AXI_arsize(smartconnect_b2_M00_AXI_ARSIZE),
        .M00_AXI_aruser(smartconnect_b2_M00_AXI_ARUSER),
        .M00_AXI_arvalid(smartconnect_b2_M00_AXI_ARVALID),
        .M00_AXI_rdata(smartconnect_b2_M00_AXI_RDATA),
        .M00_AXI_rlast(smartconnect_b2_M00_AXI_RLAST),
        .M00_AXI_rready(smartconnect_b2_M00_AXI_RREADY),
        .M00_AXI_rresp(smartconnect_b2_M00_AXI_RRESP),
        .M00_AXI_rvalid(smartconnect_b2_M00_AXI_RVALID),
        .S00_AXI_araddr(axi_datamover_b2_M_AXI_MM2S_ARADDR),
        .S00_AXI_arburst(axi_datamover_b2_M_AXI_MM2S_ARBURST),
        .S00_AXI_arcache(axi_datamover_b2_M_AXI_MM2S_ARCACHE),
        .S00_AXI_arid(axi_datamover_b2_M_AXI_MM2S_ARID),
        .S00_AXI_arlen(axi_datamover_b2_M_AXI_MM2S_ARLEN),
        .S00_AXI_arlock(1'b0),
        .S00_AXI_arprot(axi_datamover_b2_M_AXI_MM2S_ARPROT),
        .S00_AXI_arqos({1'b0,1'b0,1'b0,1'b0}),
        .S00_AXI_arready(axi_datamover_b2_M_AXI_MM2S_ARREADY),
        .S00_AXI_arsize(axi_datamover_b2_M_AXI_MM2S_ARSIZE),
        .S00_AXI_aruser(axi_datamover_b2_M_AXI_MM2S_ARUSER),
        .S00_AXI_arvalid(axi_datamover_b2_M_AXI_MM2S_ARVALID),
        .S00_AXI_rdata(axi_datamover_b2_M_AXI_MM2S_RDATA),
        .S00_AXI_rlast(axi_datamover_b2_M_AXI_MM2S_RLAST),
        .S00_AXI_rready(axi_datamover_b2_M_AXI_MM2S_RREADY),
        .S00_AXI_rresp(axi_datamover_b2_M_AXI_MM2S_RRESP),
        .S00_AXI_rvalid(axi_datamover_b2_M_AXI_MM2S_RVALID),
        .aclk(clk_wiz_0_clk_out1),
        .aresetn(rst_ps8_0_99M_interconnect_aresetn));
  gemm_system_smartconnect_b3_0 smartconnect_b3
       (.M00_AXI_araddr(smartconnect_b3_M00_AXI_ARADDR),
        .M00_AXI_arburst(smartconnect_b3_M00_AXI_ARBURST),
        .M00_AXI_arcache(smartconnect_b3_M00_AXI_ARCACHE),
        .M00_AXI_arlen(smartconnect_b3_M00_AXI_ARLEN),
        .M00_AXI_arlock(smartconnect_b3_M00_AXI_ARLOCK),
        .M00_AXI_arprot(smartconnect_b3_M00_AXI_ARPROT),
        .M00_AXI_arqos(smartconnect_b3_M00_AXI_ARQOS),
        .M00_AXI_arready(smartconnect_b3_M00_AXI_ARREADY),
        .M00_AXI_arsize(smartconnect_b3_M00_AXI_ARSIZE),
        .M00_AXI_aruser(smartconnect_b3_M00_AXI_ARUSER),
        .M00_AXI_arvalid(smartconnect_b3_M00_AXI_ARVALID),
        .M00_AXI_rdata(smartconnect_b3_M00_AXI_RDATA),
        .M00_AXI_rlast(smartconnect_b3_M00_AXI_RLAST),
        .M00_AXI_rready(smartconnect_b3_M00_AXI_RREADY),
        .M00_AXI_rresp(smartconnect_b3_M00_AXI_RRESP),
        .M00_AXI_rvalid(smartconnect_b3_M00_AXI_RVALID),
        .S00_AXI_araddr(axi_datamover_b3_M_AXI_MM2S_ARADDR),
        .S00_AXI_arburst(axi_datamover_b3_M_AXI_MM2S_ARBURST),
        .S00_AXI_arcache(axi_datamover_b3_M_AXI_MM2S_ARCACHE),
        .S00_AXI_arid(axi_datamover_b3_M_AXI_MM2S_ARID),
        .S00_AXI_arlen(axi_datamover_b3_M_AXI_MM2S_ARLEN),
        .S00_AXI_arlock(1'b0),
        .S00_AXI_arprot(axi_datamover_b3_M_AXI_MM2S_ARPROT),
        .S00_AXI_arqos({1'b0,1'b0,1'b0,1'b0}),
        .S00_AXI_arready(axi_datamover_b3_M_AXI_MM2S_ARREADY),
        .S00_AXI_arsize(axi_datamover_b3_M_AXI_MM2S_ARSIZE),
        .S00_AXI_aruser(axi_datamover_b3_M_AXI_MM2S_ARUSER),
        .S00_AXI_arvalid(axi_datamover_b3_M_AXI_MM2S_ARVALID),
        .S00_AXI_rdata(axi_datamover_b3_M_AXI_MM2S_RDATA),
        .S00_AXI_rlast(axi_datamover_b3_M_AXI_MM2S_RLAST),
        .S00_AXI_rready(axi_datamover_b3_M_AXI_MM2S_RREADY),
        .S00_AXI_rresp(axi_datamover_b3_M_AXI_MM2S_RRESP),
        .S00_AXI_rvalid(axi_datamover_b3_M_AXI_MM2S_RVALID),
        .aclk(clk_wiz_0_clk_out1),
        .aresetn(rst_ps8_0_99M_interconnect_aresetn));
  gemm_system_xlconcat_0_0 xlconcat_0
       (.In0(gemm_l2_axi_lite_regs_0_irq),
        .dout(xlconcat_0_dout));
  gemm_system_zynq_ultra_ps_e_0_0 zynq_ultra_ps_e_0
       (.maxigp0_araddr(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARADDR),
        .maxigp0_arburst(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARBURST),
        .maxigp0_arcache(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARCACHE),
        .maxigp0_arid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARID),
        .maxigp0_arlen(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARLEN),
        .maxigp0_arlock(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARLOCK),
        .maxigp0_arprot(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARPROT),
        .maxigp0_arqos(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARQOS),
        .maxigp0_arready(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARREADY),
        .maxigp0_arsize(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARSIZE),
        .maxigp0_aruser(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARUSER),
        .maxigp0_arvalid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_ARVALID),
        .maxigp0_awaddr(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWADDR),
        .maxigp0_awburst(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWBURST),
        .maxigp0_awcache(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWCACHE),
        .maxigp0_awid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWID),
        .maxigp0_awlen(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWLEN),
        .maxigp0_awlock(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWLOCK),
        .maxigp0_awprot(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWPROT),
        .maxigp0_awqos(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWQOS),
        .maxigp0_awready(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWREADY),
        .maxigp0_awsize(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWSIZE),
        .maxigp0_awuser(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWUSER),
        .maxigp0_awvalid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_AWVALID),
        .maxigp0_bid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_BID),
        .maxigp0_bready(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_BREADY),
        .maxigp0_bresp(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_BRESP),
        .maxigp0_bvalid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_BVALID),
        .maxigp0_rdata(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RDATA),
        .maxigp0_rid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RID),
        .maxigp0_rlast(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RLAST),
        .maxigp0_rready(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RREADY),
        .maxigp0_rresp(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RRESP),
        .maxigp0_rvalid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_RVALID),
        .maxigp0_wdata(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_WDATA),
        .maxigp0_wlast(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_WLAST),
        .maxigp0_wready(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_WREADY),
        .maxigp0_wstrb(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_WSTRB),
        .maxigp0_wvalid(zynq_ultra_ps_e_0_M_AXI_HPM0_FPD_WVALID),
        .maxihpm0_fpd_aclk(clk_wiz_0_clk_out1),
        .pl_clk0(zynq_ultra_ps_e_0_pl_clk0),
        .pl_ps_irq0(xlconcat_0_dout),
        .pl_resetn0(zynq_ultra_ps_e_0_pl_resetn0),
        .saxigp0_araddr(smartconnect_0_M00_AXI_ARADDR),
        .saxigp0_arburst(smartconnect_0_M00_AXI_ARBURST),
        .saxigp0_arcache(smartconnect_0_M00_AXI_ARCACHE),
        .saxigp0_arid({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp0_arlen(smartconnect_0_M00_AXI_ARLEN),
        .saxigp0_arlock(smartconnect_0_M00_AXI_ARLOCK),
        .saxigp0_arprot(smartconnect_0_M00_AXI_ARPROT),
        .saxigp0_arqos(smartconnect_0_M00_AXI_ARQOS),
        .saxigp0_arready(smartconnect_0_M00_AXI_ARREADY),
        .saxigp0_arsize(smartconnect_0_M00_AXI_ARSIZE),
        .saxigp0_aruser(smartconnect_0_M00_AXI_ARUSER[0]),
        .saxigp0_arvalid(smartconnect_0_M00_AXI_ARVALID),
        .saxigp0_awaddr(smartconnect_0_M00_AXI_AWADDR),
        .saxigp0_awburst(smartconnect_0_M00_AXI_AWBURST),
        .saxigp0_awcache(smartconnect_0_M00_AXI_AWCACHE),
        .saxigp0_awid({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp0_awlen(smartconnect_0_M00_AXI_AWLEN),
        .saxigp0_awlock(smartconnect_0_M00_AXI_AWLOCK),
        .saxigp0_awprot(smartconnect_0_M00_AXI_AWPROT),
        .saxigp0_awqos(smartconnect_0_M00_AXI_AWQOS),
        .saxigp0_awready(smartconnect_0_M00_AXI_AWREADY),
        .saxigp0_awsize(smartconnect_0_M00_AXI_AWSIZE),
        .saxigp0_awuser(smartconnect_0_M00_AXI_AWUSER[0]),
        .saxigp0_awvalid(smartconnect_0_M00_AXI_AWVALID),
        .saxigp0_bready(smartconnect_0_M00_AXI_BREADY),
        .saxigp0_bresp(smartconnect_0_M00_AXI_BRESP),
        .saxigp0_bvalid(smartconnect_0_M00_AXI_BVALID),
        .saxigp0_rdata(smartconnect_0_M00_AXI_RDATA),
        .saxigp0_rlast(smartconnect_0_M00_AXI_RLAST),
        .saxigp0_rready(smartconnect_0_M00_AXI_RREADY),
        .saxigp0_rresp(smartconnect_0_M00_AXI_RRESP),
        .saxigp0_rvalid(smartconnect_0_M00_AXI_RVALID),
        .saxigp0_wdata(smartconnect_0_M00_AXI_WDATA),
        .saxigp0_wlast(smartconnect_0_M00_AXI_WLAST),
        .saxigp0_wready(smartconnect_0_M00_AXI_WREADY),
        .saxigp0_wstrb(smartconnect_0_M00_AXI_WSTRB),
        .saxigp0_wvalid(smartconnect_0_M00_AXI_WVALID),
        .saxigp2_araddr(smartconnect_b0_M00_AXI_ARADDR),
        .saxigp2_arburst(smartconnect_b0_M00_AXI_ARBURST),
        .saxigp2_arcache(smartconnect_b0_M00_AXI_ARCACHE),
        .saxigp2_arid({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp2_arlen(smartconnect_b0_M00_AXI_ARLEN),
        .saxigp2_arlock(smartconnect_b0_M00_AXI_ARLOCK),
        .saxigp2_arprot(smartconnect_b0_M00_AXI_ARPROT),
        .saxigp2_arqos(smartconnect_b0_M00_AXI_ARQOS),
        .saxigp2_arready(smartconnect_b0_M00_AXI_ARREADY),
        .saxigp2_arsize(smartconnect_b0_M00_AXI_ARSIZE),
        .saxigp2_aruser(smartconnect_b0_M00_AXI_ARUSER[0]),
        .saxigp2_arvalid(smartconnect_b0_M00_AXI_ARVALID),
        .saxigp2_awaddr({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp2_awburst({1'b0,1'b1}),
        .saxigp2_awcache({1'b0,1'b0,1'b1,1'b1}),
        .saxigp2_awid({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp2_awlen({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp2_awlock(1'b0),
        .saxigp2_awprot({1'b0,1'b0,1'b0}),
        .saxigp2_awqos({1'b0,1'b0,1'b0,1'b0}),
        .saxigp2_awsize({1'b1,1'b0,1'b0}),
        .saxigp2_awuser(1'b0),
        .saxigp2_awvalid(1'b0),
        .saxigp2_bready(1'b0),
        .saxigp2_rdata(smartconnect_b0_M00_AXI_RDATA),
        .saxigp2_rlast(smartconnect_b0_M00_AXI_RLAST),
        .saxigp2_rready(smartconnect_b0_M00_AXI_RREADY),
        .saxigp2_rresp(smartconnect_b0_M00_AXI_RRESP),
        .saxigp2_rvalid(smartconnect_b0_M00_AXI_RVALID),
        .saxigp2_wdata({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp2_wlast(1'b0),
        .saxigp2_wstrb({1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1}),
        .saxigp2_wvalid(1'b0),
        .saxigp3_araddr(smartconnect_b1_M00_AXI_ARADDR),
        .saxigp3_arburst(smartconnect_b1_M00_AXI_ARBURST),
        .saxigp3_arcache(smartconnect_b1_M00_AXI_ARCACHE),
        .saxigp3_arid({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp3_arlen(smartconnect_b1_M00_AXI_ARLEN),
        .saxigp3_arlock(smartconnect_b1_M00_AXI_ARLOCK),
        .saxigp3_arprot(smartconnect_b1_M00_AXI_ARPROT),
        .saxigp3_arqos(smartconnect_b1_M00_AXI_ARQOS),
        .saxigp3_arready(smartconnect_b1_M00_AXI_ARREADY),
        .saxigp3_arsize(smartconnect_b1_M00_AXI_ARSIZE),
        .saxigp3_aruser(smartconnect_b1_M00_AXI_ARUSER[0]),
        .saxigp3_arvalid(smartconnect_b1_M00_AXI_ARVALID),
        .saxigp3_awaddr({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp3_awburst({1'b0,1'b1}),
        .saxigp3_awcache({1'b0,1'b0,1'b1,1'b1}),
        .saxigp3_awid({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp3_awlen({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp3_awlock(1'b0),
        .saxigp3_awprot({1'b0,1'b0,1'b0}),
        .saxigp3_awqos({1'b0,1'b0,1'b0,1'b0}),
        .saxigp3_awsize({1'b1,1'b0,1'b0}),
        .saxigp3_awuser(1'b0),
        .saxigp3_awvalid(1'b0),
        .saxigp3_bready(1'b0),
        .saxigp3_rdata(smartconnect_b1_M00_AXI_RDATA),
        .saxigp3_rlast(smartconnect_b1_M00_AXI_RLAST),
        .saxigp3_rready(smartconnect_b1_M00_AXI_RREADY),
        .saxigp3_rresp(smartconnect_b1_M00_AXI_RRESP),
        .saxigp3_rvalid(smartconnect_b1_M00_AXI_RVALID),
        .saxigp3_wdata({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp3_wlast(1'b0),
        .saxigp3_wstrb({1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1}),
        .saxigp3_wvalid(1'b0),
        .saxigp4_araddr(smartconnect_b2_M00_AXI_ARADDR),
        .saxigp4_arburst(smartconnect_b2_M00_AXI_ARBURST),
        .saxigp4_arcache(smartconnect_b2_M00_AXI_ARCACHE),
        .saxigp4_arid({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp4_arlen(smartconnect_b2_M00_AXI_ARLEN),
        .saxigp4_arlock(smartconnect_b2_M00_AXI_ARLOCK),
        .saxigp4_arprot(smartconnect_b2_M00_AXI_ARPROT),
        .saxigp4_arqos(smartconnect_b2_M00_AXI_ARQOS),
        .saxigp4_arready(smartconnect_b2_M00_AXI_ARREADY),
        .saxigp4_arsize(smartconnect_b2_M00_AXI_ARSIZE),
        .saxigp4_aruser(smartconnect_b2_M00_AXI_ARUSER[0]),
        .saxigp4_arvalid(smartconnect_b2_M00_AXI_ARVALID),
        .saxigp4_awaddr({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp4_awburst({1'b0,1'b1}),
        .saxigp4_awcache({1'b0,1'b0,1'b1,1'b1}),
        .saxigp4_awid({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp4_awlen({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp4_awlock(1'b0),
        .saxigp4_awprot({1'b0,1'b0,1'b0}),
        .saxigp4_awqos({1'b0,1'b0,1'b0,1'b0}),
        .saxigp4_awsize({1'b1,1'b0,1'b0}),
        .saxigp4_awuser(1'b0),
        .saxigp4_awvalid(1'b0),
        .saxigp4_bready(1'b0),
        .saxigp4_rdata(smartconnect_b2_M00_AXI_RDATA),
        .saxigp4_rlast(smartconnect_b2_M00_AXI_RLAST),
        .saxigp4_rready(smartconnect_b2_M00_AXI_RREADY),
        .saxigp4_rresp(smartconnect_b2_M00_AXI_RRESP),
        .saxigp4_rvalid(smartconnect_b2_M00_AXI_RVALID),
        .saxigp4_wdata({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp4_wlast(1'b0),
        .saxigp4_wstrb({1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1}),
        .saxigp4_wvalid(1'b0),
        .saxigp5_araddr(smartconnect_b3_M00_AXI_ARADDR),
        .saxigp5_arburst(smartconnect_b3_M00_AXI_ARBURST),
        .saxigp5_arcache(smartconnect_b3_M00_AXI_ARCACHE),
        .saxigp5_arid({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp5_arlen(smartconnect_b3_M00_AXI_ARLEN),
        .saxigp5_arlock(smartconnect_b3_M00_AXI_ARLOCK),
        .saxigp5_arprot(smartconnect_b3_M00_AXI_ARPROT),
        .saxigp5_arqos(smartconnect_b3_M00_AXI_ARQOS),
        .saxigp5_arready(smartconnect_b3_M00_AXI_ARREADY),
        .saxigp5_arsize(smartconnect_b3_M00_AXI_ARSIZE),
        .saxigp5_aruser(smartconnect_b3_M00_AXI_ARUSER[0]),
        .saxigp5_arvalid(smartconnect_b3_M00_AXI_ARVALID),
        .saxigp5_awaddr({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp5_awburst({1'b0,1'b1}),
        .saxigp5_awcache({1'b0,1'b0,1'b1,1'b1}),
        .saxigp5_awid({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp5_awlen({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp5_awlock(1'b0),
        .saxigp5_awprot({1'b0,1'b0,1'b0}),
        .saxigp5_awqos({1'b0,1'b0,1'b0,1'b0}),
        .saxigp5_awsize({1'b1,1'b0,1'b0}),
        .saxigp5_awuser(1'b0),
        .saxigp5_awvalid(1'b0),
        .saxigp5_bready(1'b0),
        .saxigp5_rdata(smartconnect_b3_M00_AXI_RDATA),
        .saxigp5_rlast(smartconnect_b3_M00_AXI_RLAST),
        .saxigp5_rready(smartconnect_b3_M00_AXI_RREADY),
        .saxigp5_rresp(smartconnect_b3_M00_AXI_RRESP),
        .saxigp5_rvalid(smartconnect_b3_M00_AXI_RVALID),
        .saxigp5_wdata({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .saxigp5_wlast(1'b0),
        .saxigp5_wstrb({1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1,1'b1}),
        .saxigp5_wvalid(1'b0),
        .saxihp0_fpd_aclk(clk_wiz_0_clk_out1),
        .saxihp1_fpd_aclk(clk_wiz_0_clk_out1),
        .saxihp2_fpd_aclk(clk_wiz_0_clk_out1),
        .saxihp3_fpd_aclk(clk_wiz_0_clk_out1),
        .saxihpc0_fpd_aclk(clk_wiz_0_clk_out1));
endmodule
