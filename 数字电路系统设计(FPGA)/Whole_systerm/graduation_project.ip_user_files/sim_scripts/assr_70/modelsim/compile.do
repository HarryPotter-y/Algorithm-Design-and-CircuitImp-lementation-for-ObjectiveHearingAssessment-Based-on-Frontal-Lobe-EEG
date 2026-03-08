vlib modelsim_lib/work
vlib modelsim_lib/msim

vlib modelsim_lib/msim/xil_defaultlib

vmap xil_defaultlib modelsim_lib/msim/xil_defaultlib

vlog -work xil_defaultlib  -incr \
"../../../../graduation_project.srcs/sources_1/ip/assr_70/sim/assr_70.v" \


vlog -work xil_defaultlib \
"glbl.v"

