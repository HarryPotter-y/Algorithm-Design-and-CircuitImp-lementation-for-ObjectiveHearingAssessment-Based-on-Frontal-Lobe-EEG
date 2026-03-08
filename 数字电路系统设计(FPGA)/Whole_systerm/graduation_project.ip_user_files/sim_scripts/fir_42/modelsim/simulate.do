onbreak {quit -f}
onerror {quit -f}

vsim -voptargs="+acc" -L blk_mem_gen_v8_4_4 -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip -L xpm -lib xil_defaultlib xil_defaultlib.fir_42 xil_defaultlib.glbl

do {wave.do}

view wave
view structure
view signals

do {fir_42.udo}

run -all

quit -force
