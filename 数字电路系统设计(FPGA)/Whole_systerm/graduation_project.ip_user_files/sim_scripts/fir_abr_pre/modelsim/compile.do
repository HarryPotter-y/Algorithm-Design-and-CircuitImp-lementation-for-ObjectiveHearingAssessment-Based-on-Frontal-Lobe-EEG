vlib modelsim_lib/work
vlib modelsim_lib/msim

vlib modelsim_lib/msim/xil_defaultlib

vmap xil_defaultlib modelsim_lib/msim/xil_defaultlib

vlog -work xil_defaultlib  -incr \
"../../../../graduation_project.srcs/sources_1/ip/fir_abr_pre/sim/fir_abr_pre.v" \


vlog -work xil_defaultlib \
"glbl.v"

