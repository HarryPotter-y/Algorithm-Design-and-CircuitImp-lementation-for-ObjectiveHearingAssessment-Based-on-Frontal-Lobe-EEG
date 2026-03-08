vlib modelsim_lib/work
vlib modelsim_lib/msim

vlib modelsim_lib/msim/xil_defaultlib

vmap xil_defaultlib modelsim_lib/msim/xil_defaultlib

vlog -work xil_defaultlib  -incr \
"../../../../graduation_project.srcs/sources_1/ip/buffer1_data_rename_40dB_time3/sim/buffer1_data_rename_40dB_time3.v" \


vlog -work xil_defaultlib \
"glbl.v"

