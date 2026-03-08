`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/10 22:38:55
// Design Name: 
// Module Name: justforlearn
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


module justforlearn();
reg signed [7:0] a = -8'd2; // 二进制表示：11111110
reg signed [7:0] b;

initial begin
    b = a >> 1; // 右移一位
    $display("%b", b); // 输出：11111111
end
endmodule
