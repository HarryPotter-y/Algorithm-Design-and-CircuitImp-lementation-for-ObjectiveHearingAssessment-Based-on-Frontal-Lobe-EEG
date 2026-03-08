onbreak {quit -force}
onerror {quit -force}

asim +access +r +m+buffer1_data_rename_20_dB_time2 -L xpm -L blk_mem_gen_v8_4_4 -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip -O5 xil_defaultlib.buffer1_data_rename_20_dB_time2 xil_defaultlib.glbl

do {wave.do}

view wave
view structure

do {buffer1_data_rename_20_dB_time2.udo}

run -all

endsim

quit -force
