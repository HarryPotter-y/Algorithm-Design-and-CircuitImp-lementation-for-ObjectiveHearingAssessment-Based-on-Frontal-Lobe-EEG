`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/11/12 00:57:04
// Design Name: 
// Module Name: self_check_tb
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


module self_check_tb();

logic clk               ;

logic rst_n             ;

initial begin
  rst_n      = 1 ;
  #5 rst_n   = 0 ;
  #20 rst_n   = 1;
end


always begin
  #50 clk = 0 ;
  #50 clk = 1 ;
end



logic Peak_choice_en    ;
logic [7:0] index_1_last;
logic [7:0] index_2_last;
logic [7:0] index_3_last;
assign Peak_choice_en = 1;
assign index_1_last = 'd16;
assign index_2_last = 'd46;
assign index_3_last = 'd79;
logic self_check_last;
logic accept;
self_check u_self_check(
    .clk(clk)              ,
    .rst_n(rst_n)          ,
    .rst_n_crl(rst_n)      ,// pipeline
    .en(Peak_choice_en)  ,
    
    .index_1_last(index_1_last) ,
    .index_2_last(index_2_last) ,
    .index_3_last(index_3_last) ,
    
    .last(self_check_last)  ,
    .accept(accept)
    );    
    
endmodule
