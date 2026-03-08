onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib assr_40_opt

do {wave.do}

view wave
view structure
view signals

do {assr_40.udo}

run -all

quit -force
