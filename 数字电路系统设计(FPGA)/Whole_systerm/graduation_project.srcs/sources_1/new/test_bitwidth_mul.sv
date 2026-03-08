`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/07/31 15:34:11
// Design Name: 
// Module Name: test_bitwidth_mul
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


module test_bitwidth_mul(
    input logic[15:0]a,
    input logic[15:0]b,
    output logic [31:0]c
    );
    assign c = a * b;
endmodule
