onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib activation_ram_opt

do {wave.do}

view wave
view structure
view signals

do {activation_ram.udo}

run -all

quit -force
