onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib ASSR_100_opt

do {wave.do}

view wave
view structure
view signals

do {ASSR_100.udo}

run -all

quit -force
