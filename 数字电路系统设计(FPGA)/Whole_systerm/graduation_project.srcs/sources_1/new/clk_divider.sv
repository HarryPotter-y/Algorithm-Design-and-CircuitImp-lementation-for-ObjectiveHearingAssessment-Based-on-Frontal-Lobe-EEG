`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/01/08 02:52:51
// Design Name: 
// Module Name: clk_divider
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


module clk_divider (
    input wire clk_10mhz,  // 输入的10 MHz时钟
    input wire rst,        // 复位信号
    output reg clk_1khz    // 输出的1 kHz时钟
);

    // 定义一个16位的计数器
    reg [13:0] counter;  // 计数器的最大值为9999

    always @(posedge clk_10mhz or posedge rst) begin
        if (rst) begin
            counter <= 0    ;      // 复位时计数器归零
            clk_1khz <= 0   ;     // 输出1kHz时钟归零
        end else begin
            if (counter == 4) begin
                counter <= 0    ;   // 计数器归零
                clk_1khz <= ~clk_1khz;  // 翻转输出1kHz时钟
            end else begin
                counter <= counter + 1;  // 计数器加1
            end
        end
    end

endmodule

