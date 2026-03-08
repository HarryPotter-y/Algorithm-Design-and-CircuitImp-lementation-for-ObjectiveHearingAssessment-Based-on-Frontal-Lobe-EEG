onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib average_ram_opt

do {wave.do}

view wave
view structure
view signals

do {average_ram.udo}

run -all

quit -force
