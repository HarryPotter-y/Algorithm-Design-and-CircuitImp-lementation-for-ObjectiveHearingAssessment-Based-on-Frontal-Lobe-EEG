onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib fir_abr_pre_opt

do {wave.do}

view wave
view structure
view signals

do {fir_abr_pre.udo}

run -all

quit -force
