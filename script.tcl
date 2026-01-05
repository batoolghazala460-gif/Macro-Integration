# ==============================================
# Environment Info
# ==============================================
if {[file exists /proc/cpuinfo]} {
    puts "CPU Info:"
    sh grep "model name" /proc/cpuinfo
    sh grep "cpu MHz" /proc/cpuinfo
}
puts "Hostname: [info hostname]"

# ==============================================
# Project Setup
# ==============================================
set DESIGN           dual_port_ram                 ;# Top module name
set GEN_EFF          high                          ;# Generic synthesis effort
set MAP_OPT_EFF      high                          ;# Mapping + optimization effort
set LIB_PATH        /home/cc/Downloads/Lab_05_Materials/macro_lab/dp_sram/tsdn65lplla1024x32m4s_200a/SYNOPSYS
set RTL_PATH        /home/cc/Downloads/Lab_05_Materials/macro_lab/RTL
set SDC_FILE        /home/cc/Downloads/Lab_05_Materials/macro_lab
set NETLIST_DIR     ./SynthesisOut/Netlist
set OUTPUT_DIR      ./SynthesisOut/out
set REPORT_DIR      ./SynthesisOut/RPT
     
# Create output directories if not exist
file mkdir $NETLIST_DIR
file mkdir $OUTPUT_DIR
file mkdir $REPORT_DIR

# ==============================================
# Library Setup
# ==============================================
set_db / .init_lib_search_path $LIB_PATH
read_libs {tcbn65lptc.lib tsdn65lplla1024x32m4s_200a_tt1p2v25c.lib}

# Exclude any scan-flops in the final net-list 
set_dont_use [get_lib_cells SDF*]

# ==============================================
# RTL Read & Elaboration
# ==============================================
read_hdl -language sv $RTL_PATH/dual_port_ctrl.sv
read_hdl -language sv $RTL_PATH/macro_stub.sv

# Tell Genus not to do any optimization on macro
set_dont_touch TSDN65LPLLA1024X32M4S

# Perfrom RTL compilation and binding 
elaborate $DESIGN 
check_design -unresolved

# ==============================================
# Constraints
# ==============================================
read_sdc $SDC_FILE/mem.sdc

# ==============================================
# Synthesis: Generic
# ==============================================
set_db / .syn_generic_effort $GEN_EFF
syn_generic
ungroup -all -flatten

# ==============================================
# Synthesis: Mapping
# ==============================================
set_db / .syn_map_effort $MAP_OPT_EFF
syn_map

# ==============================================
# Synthesis: Optimization
# ==============================================
set_db / .syn_opt_effort $MAP_OPT_EFF
syn_opt

# ==============================================
# Netlist & Constraints Output
# ==============================================
write_hdl $DESIGN -mapped > $NETLIST_DIR/${DESIGN}_map.v
write_sdc $DESIGN > $OUTPUT_DIR/${DESIGN}_map.sdc
write_sdf -design $DESIGN > $OUTPUT_DIR/${DESIGN}_map.sdf

# ==============================================
# Reports
# ==============================================
report_metric -format html -file synthesis_report.html
# Report Setup Timing Path Req.
report_timing -path_type full_clock -max_paths 10 > $REPORT_DIR/${DESIGN}_setup_timing.rpt
# Report Hold Timing Path Req.
# report_timing -early -path_type full_clock -max_paths 10 > $REPORT_DIR/${DESIGN}_hold_timing.rpt
report_area > $REPORT_DIR/${DESIGN}_area.rpt
report_gates > $REPORT_DIR/${DESIGN}_gates.rpt
report_power > $REPORT_DIR/${DESIGN}_power.rpt
report_qor -levels_of_logic > $REPORT_DIR/${DESIGN}_qor.rpt

# Innovus Macro-Placement commands
# summaryReport 
# reportCongestion -trialroute
# placeInstance dp_ramu1 {120 50} R0 ==== Place the macro at coordinates with orientation
# set_db inst:dp_ramu1 .place_status fixed ==== Fix the macro so placer wont move it.
# get_db inst:dp_ramu1 .place_status ==== This reports placement status of macro



# ==============================================
# GUI (Optional)
# ==============================================
gui_show
# quit

