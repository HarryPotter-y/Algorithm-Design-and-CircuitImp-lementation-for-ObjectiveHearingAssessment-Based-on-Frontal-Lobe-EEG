onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib U_NET_DATA_opt

do {wave.do}

view wave
view structure
view signals

do {U_NET_DATA.udo}

run -all

quit -force
