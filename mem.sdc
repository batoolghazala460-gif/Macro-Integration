####################################################################################################
## Clock Definition
####################################################################################################

# Create primary clock on input port "clk"
# - Name: clk
# - Period: 10 ns (100 MHz frequency)
# - Waveform: rising at 0 ns, falling at 5 ns (50% duty cycle)
create_clock -name port1_clk -period 10 -waveform {0 5} [get_ports "clk_1"]
create_generated_clock -name port2_clk -source [get_ports "clk_1"] -divide_by 2 [get_ports "clk_2"]


####################################################################################################
## Clock Uncertainty (Jitter/Skew)
####################################################################################################

# Setup uncertainty (added during setup analysis for safety margin)
set_clock_uncertainty -setup 0.2 [get_clocks "port1_clk"]

# Hold uncertainty (added during hold analysis for safety margin)
set_clock_uncertainty -hold 0.2 [get_clocks "port1_clk"]



####################################################################################################
## Clock Transition (Slew)
####################################################################################################

# Specify input transition times for the clock signal
set_clock_transition -max 0.5 [get_clocks "port1_clk"]   ;# Rise time = 0.1 ns
set_clock_transition -min 0.1 [get_clocks "port1_clk"]   ;# Fall time = 0.1 ns


####################################################################################################
## Input Constraints
####################################################################################################

# Inputs synchronized with port1_clk domain
set_input_delay -max 2.0 -clock [get_clocks "port1_clk"] [get_ports {comp_en CE0_1 WEB1 Addr_1 BWEB1 data1_in CE0_2 WEB2 Addr_2 BWEB2 data2_in}]
set_input_delay -min 0.5 -clock [get_clocks "port1_clk"] [get_ports {comp_en CE0_1 WEB1 Addr_1 BWEB1 data1_in CE0_2 WEB2 Addr_2 BWEB2 data2_in}]

####################################################################################################
## Output Constraints
####################################################################################################

set_output_delay -max 1.0 -clock [get_clocks "port1_clk"] [get_ports {data1_out data2_out}]
