onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib sin_44_opt

do {wave.do}

view wave
view structure
view signals

do {sin_44.udo}

run -all

quit -force
