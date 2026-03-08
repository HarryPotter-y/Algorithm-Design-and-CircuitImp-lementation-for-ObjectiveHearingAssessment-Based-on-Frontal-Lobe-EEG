`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/13 13:47:57
// Design Name: 
// Module Name: test_tb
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


module test_tb();

logic signed[15:0]a   ;
logic signed[15:0]b   ;
logic signed[15:0]c   ;

initial begin
    a = 'd25;
    b = 'd4 ;
end

test u_test(
    .a(a) ,
    .b(b) ,
    .c(c)
    );

endmodule
