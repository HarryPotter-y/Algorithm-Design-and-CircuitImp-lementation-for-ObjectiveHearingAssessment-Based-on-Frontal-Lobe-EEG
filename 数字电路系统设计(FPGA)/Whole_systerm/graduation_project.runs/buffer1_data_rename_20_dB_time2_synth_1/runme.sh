#!/bin/sh

# 
# Vivado(TM)
# runme.sh: a Vivado-generated Runs Script for UNIX
# Copyright 1986-2020 Xilinx, Inc. All Rights Reserved.
# 

echo "This script was generated under a different operating system."
echo "Please update the PATH and LD_LIBRARY_PATH variables below, before executing this script"
exit

if [ -z "$PATH" ]; then
  PATH=D:/Xilinx2020_1/Vitis/2020.1/bin;D:/Xilinx2020_1/Vivado/2020.1/ids_lite/ISE/bin/nt64;D:/Xilinx2020_1/Vivado/2020.1/ids_lite/ISE/lib/nt64:D:/Xilinx2020_1/Vivado/2020.1/bin
else
  PATH=D:/Xilinx2020_1/Vitis/2020.1/bin;D:/Xilinx2020_1/Vivado/2020.1/ids_lite/ISE/bin/nt64;D:/Xilinx2020_1/Vivado/2020.1/ids_lite/ISE/lib/nt64:D:/Xilinx2020_1/Vivado/2020.1/bin:$PATH
fi
export PATH

if [ -z "$LD_LIBRARY_PATH" ]; then
  LD_LIBRARY_PATH=
else
  LD_LIBRARY_PATH=:$LD_LIBRARY_PATH
fi
export LD_LIBRARY_PATH

HD_PWD='D:/verilog/code_2020_1/graduation_project_1/graduation_project.runs/buffer1_data_rename_20_dB_time2_synth_1'
cd "$HD_PWD"

HD_LOG=runme.log
/bin/touch $HD_LOG

ISEStep="./ISEWrap.sh"
EAStep()
{
     $ISEStep $HD_LOG "$@" >> $HD_LOG 2>&1
     if [ $? -ne 0 ]
     then
         exit
     fi
}

EAStep vivado -log buffer1_data_rename_20_dB_time2.vds -m64 -product Vivado -mode batch -messageDb vivado.pb -notrace -source buffer1_data_rename_20_dB_time2.tcl
