onbreak {quit -force}
onerror {quit -force}

asim +access +r +m+buffer1_data_rename_40dB_time5 -L xpm -L blk_mem_gen_v8_4_4 -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip -O5 xil_defaultlib.buffer1_data_rename_40dB_time5 xil_defaultlib.glbl

do {wave.do}

view wave
view structure

do {buffer1_data_rename_40dB_time5.udo}

run -all

endsim

quit -force
