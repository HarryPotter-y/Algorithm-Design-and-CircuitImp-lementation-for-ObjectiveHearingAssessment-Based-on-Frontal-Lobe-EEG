onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib fir_40_opt

do {wave.do}

view wave
view structure
view signals

do {fir_40.udo}

run -all

quit -force
