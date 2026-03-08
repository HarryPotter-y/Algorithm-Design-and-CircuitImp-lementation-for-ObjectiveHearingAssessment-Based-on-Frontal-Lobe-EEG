onbreak {quit -force}
onerror {quit -force}

asim +access +r +m+dft_42hz -L xpm -L blk_mem_gen_v8_4_4 -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip -O5 xil_defaultlib.dft_42hz xil_defaultlib.glbl

do {wave.do}

view wave
view structure

do {dft_42hz.udo}

run -all

endsim

quit -force
