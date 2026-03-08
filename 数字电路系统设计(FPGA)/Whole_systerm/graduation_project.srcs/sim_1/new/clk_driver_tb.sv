`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/01/08 02:54:38
// Design Name: 
// Module Name: clk_driver_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module tb_clk_divider;

    reg clk_10mhz;
    reg rst;
    wire clk_1khz;

    // 实例化clk_divider模块
    clk_divider uut (
        .clk_10mhz(clk_10mhz),
        .rst(rst),
        .clk_1khz(clk_1khz)
    );

    // 生成10 MHz时钟
    always begin
        #50 clk_10mhz = ~clk_10mhz;  // 10 MHz时钟周期为100ns
    end

    initial begin
        // 初始化信号
        clk_10mhz = 0;
        rst = 0;

        // 复位信号
        #100 rst = 1;  // 100ns后发送复位信号
        #100 rst = 0;  // 200ns后复位信号结束

        // 运行仿真一段时间，观察分频效果
        #1000000;  // 仿真时间1ms，观察1kHz时钟输出

        $finish;  // 结束仿真
    end

endmodule

