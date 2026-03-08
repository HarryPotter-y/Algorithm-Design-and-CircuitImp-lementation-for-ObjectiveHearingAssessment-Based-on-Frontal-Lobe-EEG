onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib buffer1_data_rename_40dB_time1_opt

do {wave.do}

view wave
view structure
view signals

do {buffer1_data_rename_40dB_time1.udo}

run -all

quit -force
