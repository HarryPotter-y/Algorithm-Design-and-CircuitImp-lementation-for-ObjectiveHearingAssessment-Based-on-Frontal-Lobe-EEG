##################Compress Bitstream############################
set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]

set_property PACKAGE_PIN AL8 [get_ports sys_clk_p]
set_property IOSTANDARD DIFF_SSTL12 [get_ports sys_clk_p]

create_clock -period 5.000 -name sys_clk_p -waveform {0.000 2.500} [get_ports sys_clk_p]

set_property PACKAGE_PIN AN12 [get_ports rst_n]
set_property IOSTANDARD LVCMOS33 [get_ports rst_n]

set_property PACKAGE_PIN G19 [get_ports rom_data[0]]
set_property IOSTANDARD LVCMOS33 [get_ports rom_data[0]]

set_property PACKAGE_PIN G18 [get_ports rom_data[1]]
set_property IOSTANDARD LVCMOS33 [get_ports rom_data[1]]

set_property PACKAGE_PIN B19 [get_ports rom_data[2]]
set_property IOSTANDARD LVCMOS33 [get_ports rom_data[2]]

set_property PACKAGE_PIN B18 [get_ports rom_data[3]]
set_property IOSTANDARD LVCMOS33 [get_ports rom_data[3]]

set_property PACKAGE_PIN C19 [get_ports rom_data[4]]
set_property IOSTANDARD LVCMOS33 [get_ports rom_data[4]]

set_property PACKAGE_PIN C18 [get_ports rom_data[5]]
set_property IOSTANDARD LVCMOS33 [get_ports rom_data[5]]

set_property PACKAGE_PIN A12 [get_ports rom_data[6]]
set_property IOSTANDARD LVCMOS33 [get_ports rom_data[6]]

set_property PACKAGE_PIN A13 [get_ports rom_data[7]]
set_property IOSTANDARD LVCMOS33 [get_ports rom_data[7]]

