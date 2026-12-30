# ==============================================================================
# Script  : scripts/create_project.tcl
# Project : INT8 GEMM / GEMV64 Hybrid Accelerator (Xilinx Kria KR260)
# Vivado  : 2025.2 (Project Mode)
# Usage   : vivado -mode batch -source scripts/create_project.tcl
# ==============================================================================

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir ".."]]
set proj_dir   [file join $repo_root "vivado_proj"]
set proj_name  "gemm_accelerator"
set part_name  "xck26-sfvc784-2LV-c"
set board_part "xilinx.com:kr260_som:part0:1.1"
set bd_name    "gemm_system"

puts "INFO: Creating Vivado Project Mode workspace at ${proj_dir}/${proj_name}.xpr"
create_project $proj_name $proj_dir -part $part_name -force

# Apply Kria KR260 SOM board_part if installed in local Vivado board store
if {[catch {set_property board_part $board_part [current_project]} err_msg]} {
    puts "WARNING: Could not apply board_part '${board_part}' (continuing with raw part '${part_name}'): ${err_msg}"
}

set_property target_language Verilog [current_project]
set_property default_lib xil_defaultlib [current_project]

# 1. Add Verilog-2001 synthesizable RTL sources (18 modules, referenced in place)
set rtl_dir   [file join $repo_root "hardware" "rtl_ip"]
set rtl_files [lsort [glob -nocomplain [file join $rtl_dir "*.v"]]]
if {[llength $rtl_files] == 0} {
    error "No RTL .v files found in ${rtl_dir}"
}
add_files -norecurse -fileset sources_1 $rtl_files
puts "INFO: Added [llength $rtl_files] RTL source files from ${rtl_dir}"

# 2. Add SystemVerilog self-checking testbenches to sim_1
set tb_dir   [file join $repo_root "hardware" "sim" "testbench"]
set tb_files [lsort [glob -nocomplain [file join $tb_dir "*.sv"]]]
if {[llength $tb_files] > 0} {
    add_files -norecurse -fileset sim_1 $tb_files
    set_property top tb_gemm_top_l2 [get_filesets sim_1]
    puts "INFO: Added [llength $tb_files] SystemVerilog testbenches from ${tb_dir}"
}

# 3. Add optional XDC constraints if present
set xdc_files [lsort [glob -nocomplain [file join $repo_root "hardware" "constraints" "*.xdc"]]]
if {[llength $xdc_files] > 0} {
    add_files -norecurse -fileset constrs_1 $xdc_files
}

# Update compile order before sourcing BD so module references resolve cleanly
update_compile_order -fileset sources_1

# 4. Recreate Block Design from portable hardware/system/Block_design/gemm_system.tcl
set bd_tcl [file join $repo_root "hardware" "system" "Block_design" "${bd_name}.tcl"]
if {![file exists $bd_tcl]} {
    error "Block Design TCL script not found: ${bd_tcl}"
}
source $bd_tcl
validate_bd_design
save_bd_design

set bd_file [get_files "${bd_name}.bd"]
generate_target all $bd_file

set wrapper_file [make_wrapper -files $bd_file -top]
add_files -norecurse -fileset sources_1 $wrapper_file
set_property top "${bd_name}_wrapper" [current_fileset]
update_compile_order -fileset sources_1

# 5. Match validated 250 MHz timing-closure run strategies
set_property strategy "Vivado Synthesis Defaults" [get_runs synth_1]
set_property strategy "Performance_ExplorePostRoutePhysOpt" [get_runs impl_1]

puts "INFO: Project '${proj_name}' created successfully."
puts "INFO: Next step (batch build): open ${proj_dir}/${proj_name}.xpr or run synth_1 -> impl_1 -to_step write_bitstream."
close_project
