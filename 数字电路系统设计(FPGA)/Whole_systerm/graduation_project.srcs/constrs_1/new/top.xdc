set_property PACKAGE_PIN AL8 [get_ports clk_in1_p]
set_property IOSTANDARD DIFF_SSTL12 [get_ports clk_in1_p]
create_clock -period 5.000 -name clk_in1_p -waveform {0.000 2.500} [get_ports clk_in1_p]

set_property PACKAGE_PIN AN12 [get_ports reset_n]
set_property IOSTANDARD LVCMOS33 [get_ports reset_n]

set_property PACKAGE_PIN J10 [get_ports fan]
set_property IOSTANDARD LVCMOS33 [get_ports fan]
############## UART##################
set_property PACKAGE_PIN D11 [get_ports {uart_rx}]
set_property IOSTANDARD LVCMOS33 [get_ports {uart_rx}]

set_property PACKAGE_PIN D10 [get_ports {uart_tx}]
set_property IOSTANDARD LVCMOS33 [get_ports {uart_tx}]

#set_property PACKAGE_PIN G19 [get_ports output_io_inde_last[0]]
#set_property IOSTANDARD LVCMOS33 [get_ports output_io_inde_last[0]]

#set_property PACKAGE_PIN G18 [get_ports output_io_inde_last[1]]
#set_property IOSTANDARD LVCMOS33 [get_ports output_io_inde_last[1]]

#set_property PACKAGE_PIN B19 [get_ports output_io_inde_last[2]]
#set_property IOSTANDARD LVCMOS33 [get_ports output_io_inde_last[2]]

#set_property PACKAGE_PIN B18 [get_ports output_io_inde_last[3]]
#set_property IOSTANDARD LVCMOS33 [get_ports output_io_inde_last[3]]

#set_property PACKAGE_PIN C19 [get_ports output_io_inde_last[4]]
#set_property IOSTANDARD LVCMOS33 [get_ports output_io_inde_last[4]]

#set_property PACKAGE_PIN C18 [get_ports output_io_inde_last[5]]
#set_property IOSTANDARD LVCMOS33 [get_ports output_io_inde_last[5]]

#set_property PACKAGE_PIN A12 [get_ports output_io_inde_last[6]]
#set_property IOSTANDARD LVCMOS33 [get_ports output_io_inde_last[6]]

#set_property PACKAGE_PIN A13 [get_ports output_io_inde_last[7]]
#set_property IOSTANDARD LVCMOS33 [get_ports output_io_inde_last[7]]

#set_property PACKAGE_PIN B13 [get_ports mode[0]]
#set_property IOSTANDARD LVCMOS33 [get_ports mode[0]]

#set_property PACKAGE_PIN C13 [get_ports mode[1]]
#set_property IOSTANDARD LVCMOS33 [get_ports mode[1]]

#set_property PACKAGE_PIN A20 [get_ports mode[2]]
#set_property IOSTANDARD LVCMOS33 [get_ports mode[2]]

#set_property PACKAGE_PIN B20 [get_ports mode[3]]
#set_property IOSTANDARD LVCMOS33 [get_ports mode[3]]

#set_property PACKAGE_PIN A15 [get_ports top_0_en]
#set_property IOSTANDARD LVCMOS33 [get_ports top_0_en]

#set_property PACKAGE_PIN B15 [get_ports fir_en]
#set_property IOSTANDARD LVCMOS33 [get_ports fir_en]
    
#set_property PACKAGE_PIN A22 [get_ports minmax_en]
#set_property IOSTANDARD LVCMOS33 [get_ports minmax_en]

#set_property PACKAGE_PIN A21 [get_ports average_finish]
#set_property IOSTANDARD LVCMOS33 [get_ports average_finish]
    
#set_property PACKAGE_PIN B12 [get_ports db_level[0]]
#set_property IOSTANDARD LVCMOS33 [get_ports db_level[0]]

#set_property PACKAGE_PIN C12 [get_ports db_level[1]]
#set_property IOSTANDARD LVCMOS33 [get_ports db_level[1]]

#set_property PACKAGE_PIN AG15 [get_ports db_level[2]]
#set_property IOSTANDARD LVCMOS33 [get_ports db_level[2]]

#set_property PACKAGE_PIN AF15 [get_ports db_level[3]]
#set_property IOSTANDARD LVCMOS33 [get_ports db_level[3]]

#set_property PACKAGE_PIN AE14 [get_ports db_level[4]]
#set_property IOSTANDARD LVCMOS33 [get_ports db_level[4]]

#set_property PACKAGE_PIN AE15 [get_ports db_level[5]]
#set_property IOSTANDARD LVCMOS33 [get_ports db_level[5]]

#set_property PACKAGE_PIN G14 [get_ports AERP_FINISH]
#set_property IOSTANDARD LVCMOS33 [get_ports AERP_FINISH]

#set_property PACKAGE_PIN G15 [get_ports db_level_ASSR[0]]
#set_property IOSTANDARD LVCMOS33 [get_ports db_level_ASSR[0]]

#set_property PACKAGE_PIN AK14 [get_ports db_level_ASSR[1]]
#set_property IOSTANDARD LVCMOS33 [get_ports db_level_ASSR[1]]

#set_property PACKAGE_PIN AK15 [get_ports db_level_ASSR[2]]
#set_property IOSTANDARD LVCMOS33 [get_ports db_level_ASSR[2]]

#set_property PACKAGE_PIN AH13 [get_ports db_level_ASSR[3]]
#set_property IOSTANDARD LVCMOS33 [get_ports db_level_ASSR[3]]

#set_property PACKAGE_PIN AH14 [get_ports db_level_ASSR[4]]
#set_property IOSTANDARD LVCMOS33 [get_ports db_level_ASSR[4]]

#set_property PACKAGE_PIN AP14 [get_ports ASSR_FINISH]
#set_property IOSTANDARD LVCMOS33 [get_ports ASSR_FINISH]

#set_property PACKAGE_PIN AN14 [get_ports output_io_last]
#set_property IOSTANDARD LVCMOS33 [get_ports output_io_last]

#set_property PACKAGE_PIN G16 [get_ports ABR_FINISH]
#set_property IOSTANDARD LVCMOS33 [get_ports ABR_FINISH]

#set_property PACKAGE_PIN H16 [get_ports ASSR_first_finish]
#set_property IOSTANDARD LVCMOS33 [get_ports ASSR_first_finish]

#set_property PACKAGE_PIN J15 [get_ports AERP_first_finish]
#set_property IOSTANDARD LVCMOS33 [get_ports AERP_first_finish]

#set_property PACKAGE_PIN J16 [get_ports debug]
#set_property IOSTANDARD LVCMOS33 [get_ports debug]
