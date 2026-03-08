onbreak {quit -f}
onerror {quit -f}

vsim -voptargs="+acc" -L blk_mem_gen_v8_4_4 -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip -L xpm -lib xil_defaultlib xil_defaultlib.buffer1_data_rename_40dB_time6 xil_defaultlib.glbl

do {wave.do}

view wave
view structure
view signals

do {buffer1_data_rename_40dB_time6.udo}

run -all

quit -force
