vlib modelsim_lib/work
vlib modelsim_lib/msim

vlib modelsim_lib/msim/xil_defaultlib

vmap xil_defaultlib modelsim_lib/msim/xil_defaultlib

vlog -work xil_defaultlib  -incr "+incdir+../../../../graduation_project.srcs/sources_1/ip/ila_average/hdl/verilog" \
"../../../../graduation_project.srcs/sources_1/ip/ila_average/sim/ila_average.v" \


vlog -work xil_defaultlib \
"glbl.v"

