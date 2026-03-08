-makelib xcelium_lib/xpm -sv \
  "D:/Xilinx2020_1/Vivado/2020.1/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv" \
  "D:/Xilinx2020_1/Vivado/2020.1/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv" \
-endlib
-makelib xcelium_lib/xpm \
  "D:/Xilinx2020_1/Vivado/2020.1/data/ip/xpm/xpm_VCOMP.vhd" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  "../../../../graduation_project.srcs/sources_1/ip/ila_average/sim/ila_average.v" \
-endlib
-makelib xcelium_lib/xil_defaultlib \
  glbl.v
-endlib

