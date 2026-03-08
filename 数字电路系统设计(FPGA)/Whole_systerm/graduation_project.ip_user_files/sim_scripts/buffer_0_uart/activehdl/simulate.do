onbreak {quit -force}
onerror {quit -force}

asim +access +r +m+buffer_0_uart -L xpm -L blk_mem_gen_v8_4_4 -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip -O5 xil_defaultlib.buffer_0_uart xil_defaultlib.glbl

do {wave.do}

view wave
view structure

do {buffer_0_uart.udo}

run -all

endsim

quit -force
