onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib assr_50_opt

do {wave.do}

view wave
view structure
view signals

do {assr_50.udo}

run -all

quit -force
