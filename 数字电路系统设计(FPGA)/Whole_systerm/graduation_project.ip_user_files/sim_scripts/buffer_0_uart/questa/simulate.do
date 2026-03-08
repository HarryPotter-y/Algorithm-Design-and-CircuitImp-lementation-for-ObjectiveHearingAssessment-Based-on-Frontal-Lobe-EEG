onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib buffer_0_uart_opt

do {wave.do}

view wave
view structure
view signals

do {buffer_0_uart.udo}

run -all

quit -force
