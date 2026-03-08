`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/11 02:30:20
// Design Name: 
// Module Name: top_tb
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


module top_tb();

logic rst_n     ;
logic clk       ;
logic en        ;
logic finish    ;
logic [2:0]mode ;
initial begin
    en = 1  ;
    mode = 'd3;
end

initial begin
  rst_n      = 1 ;
  #5 rst_n   = 0 ;
  #20 rst_n   = 1 ;
end

always begin
  #50 clk = 0 ;
  #50 clk = 1 ;
end

top u_top(
    .clk(clk)     ,
    .en(en)      ,
    .rst_n(rst_n)   ,
    .mode(mode),
    .finish(finish)
    );

endmodule
