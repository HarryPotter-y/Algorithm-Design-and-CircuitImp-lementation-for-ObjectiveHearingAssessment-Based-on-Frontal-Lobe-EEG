onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib dft_36hz_opt

do {wave.do}

view wave
view structure
view signals

do {dft_36hz.udo}

run -all

quit -force
