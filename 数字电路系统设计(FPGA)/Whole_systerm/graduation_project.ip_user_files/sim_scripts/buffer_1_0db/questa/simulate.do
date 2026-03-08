onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib buffer_1_0db_opt

do {wave.do}

view wave
view structure
view signals

do {buffer_1_0db.udo}

run -all

quit -force
