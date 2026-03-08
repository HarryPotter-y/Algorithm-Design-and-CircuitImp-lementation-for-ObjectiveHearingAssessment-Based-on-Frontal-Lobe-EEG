onbreak {quit -force}
onerror {quit -force}

asim +access +r +m+fir_abr_pre -L xpm -L blk_mem_gen_v8_4_4 -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip -O5 xil_defaultlib.fir_abr_pre xil_defaultlib.glbl

do {wave.do}

view wave
view structure

do {fir_abr_pre.udo}

run -all

endsim

quit -force
