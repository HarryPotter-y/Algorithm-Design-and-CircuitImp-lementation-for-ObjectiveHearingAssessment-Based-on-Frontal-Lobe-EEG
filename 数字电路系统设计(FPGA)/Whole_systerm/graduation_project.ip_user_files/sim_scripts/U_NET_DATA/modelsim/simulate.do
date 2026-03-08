onbreak {quit -f}
onerror {quit -f}

vsim -voptargs="+acc" -L blk_mem_gen_v8_4_4 -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip -L xpm -lib xil_defaultlib xil_defaultlib.U_NET_DATA xil_defaultlib.glbl

do {wave.do}

view wave
view structure
view signals

do {U_NET_DATA.udo}

run -all

quit -force
