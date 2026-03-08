onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib fir_38_opt

do {wave.do}

view wave
view structure
view signals

do {fir_38.udo}

run -all

quit -force
