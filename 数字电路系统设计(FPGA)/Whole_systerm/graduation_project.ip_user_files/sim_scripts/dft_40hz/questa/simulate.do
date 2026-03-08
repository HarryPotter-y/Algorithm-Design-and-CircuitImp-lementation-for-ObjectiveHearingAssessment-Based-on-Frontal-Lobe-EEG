onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib dft_40hz_opt

do {wave.do}

view wave
view structure
view signals

do {dft_40hz.udo}

run -all

quit -force
