# KR260 localK at 250 MHz

This note records a local implementation based on `a761d620` with the MM2S changes for HW_VERSION `0x00090003`. The existing v3.1 results for `0x00090002` remain the reference. Two builds can share a hardware version, so identify the image by its SHA-256.

## What changed

The shared MM2S channel and B0 through B3 now report read status independently. The top counts accepted commands and returned statuses per port, latches failures on CTRL[3] and holds completion until outstanding reads retire. The host must sample CTRL once per poll because reads clear DONE. Use the output only when BUSY is clear, DONE is set and ERR is clear. On timeout, keep buffers reserved until the previous DMA activity has been safely stopped or isolated.

## Implementation results

| Metric | v3.1 reference | localK |
| --- | ---: | ---: |
| PL target | 250 MHz | 250 MHz |
| Worst setup slack | +0.026 ns | +0.050 ns |
| Worst hold slack | +0.010 ns | +0.010 ns |
| LUT | 34,657 | 34,870 |
| FF | 53,769 | 54,057 |
| DSP | 385 | 385 |
| BRAM tiles | 104.5 | 104.5 |
| URAM | 20 | 20 |

Vivado 2025.2 reported zero routing errors, TNS = THS = 0 and 123 DRC warnings (111 DSP pipelining, 12 RAM collision advisories). The reported slack belongs to this placement. A standard project rebuild can give different results.

The run started from a synthesized checkpoint for the MM2S design on `xck26-sfvc784-2LV-c`. After `opt_design`, the hard Pblock below covered 28 cells. The run used `place_design -directive ExtraTimingOpt`, `phys_opt_design -directive Explore` and `route_design -directive NoTimingRelaxation`. The cell names depend on synthesis. Check the selected cells and timing when rebuilding. The snippet adds a count check before applying the Pblock. The default `scripts/create_project.tcl` at the v3.1 baseline does not apply this Pblock.

```tcl
set pb [create_pblock pb_k]
resize_pblock $pb -add {SLICE_X22Y127:SLICE_X24Y134}
set_property IS_SOFT false $pb
set cells [get_cells -quiet -hier -filter {IS_PRIMITIVE == 1 && (NAME =~ */r_k_total_r_reg* || NAME =~ */u_l2_tiling_agu/done_o_reg_i_191 || NAME =~ */u_l2_tiling_agu/done_o_reg_i_190 || NAME =~ */u_l2_tiling_agu/done_o_i_152 || NAME =~ */u_l2_tiling_agu/done_o_reg_i_94 || NAME =~ */u_l2_tiling_agu/done_o_i_32 || NAME =~ */u_l2_tiling_agu/done_o_i_15 || NAME =~ */u_l2_tiling_agu/done_o_i_7 || NAME =~ */u_l2_tiling_agu/done_o_i_3)}]
if {[llength $cells] != 28} {error "Review localK cell selection before implementation"}
add_cells_to_pblock $pb $cells
```

## Saved simulation results

All 77 existing regression checks passed. The separate 44-case fault and control suite gave the following observations.

| Observation | Cases |
| --- | ---: |
| Correct completion | 14 |
| DONE and ERR on a read failure | 10 |
| ERR while BUSY on an injected zero-length command | 1 |
| BUSY without ERR at the 8,192-cycle observation limit | 19 |

All 11 observed DataMover read error reports surfaced through ERR. The induced stalls are simulation scenarios. The design has no hardware watchdog. Detecting a failure does not guarantee autonomous recovery or protect data already written to memory.

**Measured image SHA-256**

`b6395392923e9a794cbe91582f911d34be65b3d979976716cd513f32f325fa8b`

Implementation evidence came from the saved routed timing, utilization and DRC reports, plus the XSim regression summary and DMA comparison table. The 18 RTL inputs match the recorded local simulation and placement manifests before Git line-ending normalization.
