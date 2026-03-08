onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib buffer1_data_rename_20_dB_time2_opt

do {wave.do}

view wave
view structure
view signals

do {buffer1_data_rename_20_dB_time2.udo}

run -all

quit -force
