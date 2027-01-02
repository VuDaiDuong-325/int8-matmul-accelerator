# INT8 GEMM / GEMV64 Hybrid Hardware Accelerator (Kria KV260 / KR260)

> **MM2S patch for v3.1, HW_VERSION `0x0009_0003`.** Read errors from the shared DataMover and B0–B3 set CTRL[3] at offset `0x2C`. Discard the entire output on ERR. Wait for BUSY to clear before buffer reuse. If the software timeout expires, keep buffers reserved until the DMA subsystem is safely quiesced. No hardware watchdog. Historical measurements below predate this patch. Rebuild the bitstream and use the matching driver before deployment.

A Programmable Logic (PL) **Hybrid Dual-Engine** hardware accelerator for **INT8 matrix multiplication (`GEMM`)** and **streaming vector-matrix multiplication (`GEMV`)** on the AMD/Xilinx Zynq UltraScale+ MPSoC (Kria KV260 / KR260, `xck26-sfvc784-2LV-c`). Running at **250 MHz** (`HW_VERSION = 0x0009_0002`, `Level 3A v3.1`), it pairs a $16 \times 16$ **Output-Stationary Systolic Array** (peak **128.0 GOPS**) for compute-bound prefill/encoder layers with a **64-MAC 4-Port Streaming GEMV Engine** fed by `4×HP0..HP3` (`512-bit` wide) for memory-bound autoregressive LLM decode.

---

## Overview

Given row-major INT8 activations $A_{M \times K}$ and weights $B_{K \times N}$ in DDR4 memory, the accelerator dynamically dispatches workloads across two hardware engines that share the same striped weight layout (`b_striped = 1`, zero extra CMA footprint) and the same per-channel requantization pipeline:

1. **Compute-Bound Path ($M > 1$, Encoder & Prefill):** `axi_datamover_0` (`HPC0`) streams $256 \times 256 \times 256$ L2 blocks into double-buffered BRAM/URAM storage, feeding the $16 \times 16$ Output-Stationary Systolic Array (`256` DSP48E2 MACs/cycle @ `250 MHz` = **128.0 GOPS**).
2. **Memory-Bound Path ($M = 1$, LLM Decode):** Four parallel AXI DataMovers (`axi_datamover_b0..b3` on `HP0..HP3`, `512-bit` aggregate width) stream 4-way striped weight banks directly into `gemv_engine_64mac` (`64` INT8 MACs/cycle @ `250 MHz`, saturating Kria KR260 DDR4-2133 read bandwidth).

```mermaid
flowchart LR
    DDR[(DDR4)] -- "HPC0 MM2S (A, B, params)" --> DM0[AXI DataMover 0]
    DDR -- "HP0..HP3 MM2S (512-bit Striped B0..B3)" --> DMB["4x AXI DataMovers<br/>(b0..b3)"]
    DM0 --> AGU["L2 Tiling AGU<br/>(Ping-Pong BRAM / URAM)"]
    AGU --> CORE["16x16 Systolic Array<br/>(Output-Stationary @ 250 MHz)"]
    CORE --> ACC["INT32 Accumulator<br/>(UltraRAM + OREG)"]
    DMB --> GEMV["64-MAC Streaming GEMV<br/>(M=1 Decode @ 250 MHz)"]
    ACC --> RS["Shared Per-Channel Requant<br/>INT32 to INT8 + Sat Flag"]
    GEMV --> POST["GEMV Post-S2MM Writer"]
    POST <--> RS
    RS --> DM0
    ACC -- "raw INT32" --> DM0
    POST -- "C8 / C32" --> DM0
    DM0 -- "HPC0 S2MM (C8 / C32 + Status)" --> DDR
    PS["ARM Cortex-A53 PS"] -- "AXI4-Lite (12-bit, 4 KB)" --> REG["Control & Perf Registers<br/>(v3.1 Hardened)"]
    REG --> AGU
    REG --> GEMV
```

### Key Features (`Level 3A v3.1` — `0x0009_0002 @ 250 MHz`)

* **Hybrid Dual-Engine Architecture:** $16 \times 16$ Output-Stationary Systolic Array (**128.0 GOPS** peak) + 64-MAC 4-Port Streaming GEMV (**64** MACs/cycle across `HP0..HP3`), sharing weight memory (`b_striped`) and the 64-DSP per-channel requantization unit (`385` DSP48E2 total).
* **Arbitrary Matrix Dimensions:** Supports $M, K, N \in [1, 1\,048\,575]$ with automatic hardware zero-padding and boundary `TKEEP` masking (only DDR row strides require 16-byte alignment).
* **Hardened AMBA AXI4-Lite & DMA Error Handling (`v3.1`):**
  * Full `B`/`R` back-pressure compliance (`!VALID || READY` handshake slots), uniform 4-lane `S_AXI_WSTRB[3:0]` byte enables, `BUSY`-gated config/start protection (returns `OKAY` without hanging AXI), and 12-bit (`4 KB`) non-aliasing address decode.
  * S2MM AXI4-MM error propagation (`SLVERR` / `DECERR` / `INTERR`) into `CTRL[3]` (`err_o`) on both the 16×16 GEMM and 64-MAC GEMV paths.
  * 5 hardware performance counters (`0x44..0x54`) and per-row saturation tracking (`sat_status`, `sat_row_mask`).
* **Zero-Copy CMA DMA-BUF Driver (`kr260_npu_driver.h`):** Allocates contiguous cacheable DDR buffers via `/dev/dma_heap/reserved` with user-space ARMv8 cache maintenance (`dc cvac` / `dc civac`), `dsb sy` barriers, `BUSY` guards, and strict `2 GiB DDR_LOW` physical address enforcement.

---

## Vivado 2025.2 Implementation Summary (`xck26-sfvc784-2LV-c @ 250 MHz`)

Built cleanly in **Vivado 2025.2** (`Vivado Synthesis Defaults` + `Performance_ExplorePostRoutePhysOpt`) with **`0` errors, `0` critical warnings, and `0` warnings at `write_bitstream`**:

| Metric | Value (`Level 3A v3.1`, `0x0009_0002`) | Utilization / Margin |
| :--- | :---: | :---: |
| **Target Clock Frequency (`pl_clk` via MMCM)** | **250.000 MHz** (`4.000 ns` period) | **WNS = `+0.026 ns`** (`TNS = 0.000 ns`, `0` failing) |
| **Hold / Pulse-Width Slack** | **WHS = `+0.010 ns`** / **WPWS = `+0.500 ns`** | `THS = 0.000 ns` / `TPWS = 0.000 ns` |
| **CLB LUTs / Registers (FF)** | `34,657` LUTs / `53,769` FFs | `29.59%` LUT / `22.95%` FF |
| **DSP48E2 Slices** | `385` / `1,248` | `30.85%` |
| **Block RAM (36 Kb) / UltraRAM (288 Kb)** | `104.5` BRAM / `20` URAM | `72.57%` BRAM / `31.25%` URAM |
| **Vivado Post-Route On-Chip Power / Tj** | **`4.444 W`** (`Tj = 35.3°C`) | `0` `write_bitstream` warnings |

### Rebuilding the Vivado Project from Source (Batch TCL)

```bash
vivado -mode batch -source scripts/create_project.tcl
```

This creates a portable Project Mode workspace in `vivado_proj/gemm_accelerator.xpr` referencing all 18 Verilog-2001 RTL modules in `hardware/rtl_ip/`, all 5 SystemVerilog testbenches in `hardware/sim/testbench/`, and the portable Block Design script `hardware/system/Block_design/gemm_system.tcl`.

---

## Design Verification (SystemVerilog Testplan & Simulation)

Prior to on-board FPGA deployment, the entire RTL hierarchy is linted (`0` errors / `0` warnings under strict Verilog-2001 rules) and verified bottom-up in **Vivado Simulator (`xsim 2025.2`)** using **5 self-checking SystemVerilog testbenches** (**77 unique test cases**, **`100%` PASS / `0` errors**):

| Testbench (`hardware/sim/testbench/`) | Verification Plan (`hardware/sim/testplan/`) | Target DUT (`hardware/rtl_ip/`) | Test Cases | Key Verification Scope & Simulation Result (`xsim 2025.2`) |
| :--- | :--- | :--- | :-: | :--- |
| [`tb_requant_pc.sv`](hardware/sim/testbench/tb_requant_pc.sv) | [`tb_requant_pc_vp.csv`](hardware/sim/testplan/tb_requant_pc_vp.csv) | `int32_int8_requant_pc` (`int32_int8_rescale.v`) | **17** (`RQ_001..017`) | 7-cycle latency, 33b/65b signed overflow, `shift=0/1/62`, 0.5-LSB round-half-up, symmetric saturation `sat_sym_i` & `out_sat_o`. **PASS (`0` errors)** |
| [`tb_axil_regs.sv`](hardware/sim/testbench/tb_axil_regs.sv) | [`tb_axil_regs_vp.csv`](hardware/sim/testplan/tb_axil_regs_vp.csv) | `gemm_l2_axi_lite_regs` (`gemm_l2_axi_lite_regs.v`) | **19** (`AXL_001..019`) | Full 4-lane `WSTRB[3:0]`, stalled `B`/`R` back-pressure, `BUSY` config/start lock, 12-bit 4 KB non-aliasing, Clear-on-Read `done_sticky`/`irq_o` (3 seeds). **PASS (`0` errors)** |
| [`tb_gemm_compute_core.sv`](hardware/sim/testbench/tb_gemm_compute_core.sv) | [`tb_gemm_compute_core_vp.csv`](hardware/sim/testplan/tb_gemm_compute_core_vp.csv) | `gemm_compute_core` (+ 7 submodules) | **16** (`CC_001..016`) | Diagonal skew wavefront, $K=4096$ signed extremes, `MIN_PERIOD=48` guard, zero-bubble ping-pong chaining, `core_run_o`, FIFO C back-pressure. **PASS (`0` errors)** |
| [`tb_gemv_engine_64mac.sv`](hardware/sim/testbench/tb_gemv_engine_64mac.sv) | [`tb_gemv_engine_64mac_vp.csv`](hardware/sim/testplan/tb_gemv_engine_64mac_vp.csv) | `gemv_engine_64mac` + `gemv_mac_lane` | **6** (`GV_001..006`) | 4-port parallel striped `B0..B3` streaming (`17` jobs), odd $K/N$ padding immunity, Qwen2 Decode shapes (`qkv` `99.59%` eff), `0/30/60/80%` asymmetric DDR skew, negative config rejection, multi-command `B` chunking. **PASS (`0` errors)** |
| [`tb_gemm_top_l2.sv`](hardware/sim/testbench/tb_gemm_top_l2.sv) | [`tb_gemm_top_l2_vp.csv`](hardware/sim/testplan/tb_gemm_top_l2_vp.csv) | `gemm_top_l2` (`l2_tiling_agu.v` + `gemv_engine_64mac.v` + `gemv_post_s2mm.v`) + `gemm_l2_axi_lite_regs` | **19** (`TOP_001..019`) | All 3 output modes, GEMM + GEMV64 striped mode, invalid-config checks, odd $M/K/N$ canary guards, multi-channel DMA stalls, `TOP_019` S2MM `DECERR`/`SLVERR` & recovery. **PASS (`0` errors)** |

---

## On-Board Verification & Benchmark Results (`Kria KR260 @ 250 MHz`, `v3.1`)

Measured directly on the **Xilinx Kria KR260** with the hardened **`Level 3A v3.1` (`HW_VERSION = 0x0009_0002 @ 250.000 MHz`)** bitstream (`sudo env NPU_PL_OK=1 ./gemm_test --sweep`, `mode=3` verifying both **INT8** and **raw INT32** outputs simultaneously against the CPU reference, edge-biased random inputs in $[-128, 127]$, `seed=42`). **PASS** indicates a 100% bit-exact match on all output elements and `0` corrupted DDR padding bytes:

| Case | Matrix Shape ($M \times K \times N$) | $k_{\text{dim}}$ | CPU Ref (ms) | Transfer In (ms) | HW Exec (ms) | Transfer Out (ms) | Total HW (ms) | HW Throughput (GOPS) | Speedup (Total / Compute) | Status |
| :-: | :--- | :-: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | :-: |
| 1 | `1 x 1 x 1` | 32 | 0.003 | 0.003 | 0.002 | 0.001 | 0.006 | 0.0009 | **0.48x / 1.28x** | **PASS** |
| 2 | `256 x 256 x 256` | 128 | 67.520 | 0.041 | 0.704 | 0.398 | 1.143 | **47.68** | **59.08x / 95.94x** | **PASS** |
| 3 | `512 x 512 x 512` | 128 | 522.459 | 0.266 | 3.662 | 1.740 | 5.668 | **73.30** | **92.17x / 142.67x** | **PASS** |
| 4 | `17 x 33 x 19` | 64 | 0.061 | 0.002 | 0.009 | 0.002 | 0.014 | 2.30 | **4.43x / 6.56x** | **PASS** |
| 5 | `257 x 257 x 257` | 64 | 67.708 | 0.044 | 0.838 | 0.185 | 1.067 | **40.49** | **63.43x / 80.76x** | **PASS** |
| 6 | `2048 x 32 x 2048` | 32 | 736.162 | 0.131 | 28.024 | 29.384 | 57.539 | 9.58 | **12.79x / 26.27x** | **PASS** |

* **Additional On-Board `v3.1` (`0x0009_0002 @ 250 MHz`) Verification:**
  * **10-Case Boundary / Irregular Shape Suite (`mode=1`, INT8):** **`10/10` PASS** bit-exact (including `1×1×1`, `1×300×1`, `255×1×300`, `513×129×255`, `2048×32×2048`, and `1500×100×1037` reaching **`94.23 GOPS` / `204.76x`** compute speedup).
  * **41-Layer Qwen2-Audio GEMM Suite (`run_all_functions.py`):** **`41/41` PASS** bit-exact (`0` INT8 / INT32 mismatches), reaching **`126.16 GOPS` (`98.56%`** of the `128.0 GOPS` theoretical ceiling on `L00/fc2`).

---

## Project Structure

```text
int8-matmul-accelerator/
├── LICENSE
├── README.md
├── docs/
│   └── images/                        # On-board KR260 benchmark screenshots
├── scripts/
│   └── create_project.tcl             # Portable Vivado 2025.2 project builder (xck26 / KR260 @ 250 MHz)
├── hardware/
│   ├── rtl_ip/                        # 18 Verilog-2001 RTL modules (16x16 OS GEMM + 64-MAC GEMV + Shared Requant + AXI-Lite)
│   ├── sim/
│   │   ├── testplan/                  # 5 CSV verification plans (*_vp.csv, 77 tests, 1-to-1 Test_ID traceable)
│   │   └── testbench/                 # 5 self-checking SystemVerilog testbenches (77 tests, Vivado xsim)
│   └── system/
│       ├── gemm_system.v              # Synthesized Block Design netlist
│       ├── gemm_system_wrapper.v      # Top-level HDL wrapper
│       └── Block_design/              # Vivado Block Design (gemm_system.bd, gemm_system.bda, gemm_system.tcl)
└── software/
    ├── drivers/                       # User-space CMA DMA-BUF (/dev/dma_heap) and /dev/mem NPU drivers (v3.1)
    └── benchmarks/                    # On-board C verification suites (gemm_test, regver) and DDR bandwidth probes
```

---

## Links
* **End-to-End Application (Qwen2-Audio Dialogue Acceleration on Kria KR260):** [`qwen2-audio-fpga-accelerator`](https://github.com/VuDaiDuong-325/qwen2-audio-fpga-accelerator)

---

*Project by:*
* **Nguyen Dang Phuong Duy** - [DuyNDP](https://github.com/DuyNDP)
* **Vu Dai Duong** - [VuDaiDuong_325](https://github.com/VuDaiDuong-325)
