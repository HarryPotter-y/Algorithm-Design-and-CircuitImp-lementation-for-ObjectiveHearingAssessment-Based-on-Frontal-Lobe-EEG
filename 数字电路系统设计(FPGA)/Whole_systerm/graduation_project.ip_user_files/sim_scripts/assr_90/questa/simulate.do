onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib assr_90_opt

do {wave.do}

view wave
view structure
view signals

do {assr_90.udo}

run -all

quit -force
