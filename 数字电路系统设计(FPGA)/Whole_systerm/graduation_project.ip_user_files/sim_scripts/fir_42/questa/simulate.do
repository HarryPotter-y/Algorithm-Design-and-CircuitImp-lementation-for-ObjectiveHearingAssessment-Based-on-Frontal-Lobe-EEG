onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib fir_42_opt

do {wave.do}

view wave
view structure
view signals

do {fir_42.udo}

run -all

quit -force
