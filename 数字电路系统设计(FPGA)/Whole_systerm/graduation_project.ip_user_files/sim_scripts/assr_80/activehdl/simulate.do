onbreak {quit -force}
onerror {quit -force}

asim +access +r +m+assr_80 -L xpm -L blk_mem_gen_v8_4_4 -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip -O5 xil_defaultlib.assr_80 xil_defaultlib.glbl

do {wave.do}

view wave
view structure

do {assr_80.udo}

run -all

endsim

quit -force
