vlib modelsim_lib/work
vlib modelsim_lib/msim

vlib modelsim_lib/msim/xil_defaultlib

vmap xil_defaultlib modelsim_lib/msim/xil_defaultlib

vlog -work xil_defaultlib  -incr \
"../../../../graduation_project.srcs/sources_1/ip/dft_40hz/sim/dft_40hz.v" \


vlog -work xil_defaultlib \
"glbl.v"

