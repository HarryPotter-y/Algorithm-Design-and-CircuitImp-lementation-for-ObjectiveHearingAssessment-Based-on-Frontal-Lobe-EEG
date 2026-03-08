onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib assr_70_opt

do {wave.do}

view wave
view structure
view signals

do {assr_70.udo}

run -all

quit -force
