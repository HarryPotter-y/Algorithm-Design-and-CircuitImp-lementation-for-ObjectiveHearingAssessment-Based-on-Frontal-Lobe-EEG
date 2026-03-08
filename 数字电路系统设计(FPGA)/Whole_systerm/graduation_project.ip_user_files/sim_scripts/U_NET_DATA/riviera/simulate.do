onbreak {quit -force}
onerror {quit -force}

asim +access +r +m+U_NET_DATA -L xpm -L blk_mem_gen_v8_4_4 -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip -O5 xil_defaultlib.U_NET_DATA xil_defaultlib.glbl

do {wave.do}

view wave
view structure

do {U_NET_DATA.udo}

run -all

endsim

quit -force
