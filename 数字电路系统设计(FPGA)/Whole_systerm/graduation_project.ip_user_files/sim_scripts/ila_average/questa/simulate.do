onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib ila_average_opt

do {wave.do}

view wave
view structure
view signals

do {ila_average.udo}

run -all

quit -force
