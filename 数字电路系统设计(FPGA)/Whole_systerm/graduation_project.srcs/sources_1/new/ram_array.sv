`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/07 16:42:22
// Design Name: 
// Module Name: ram_array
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


module ram_array(
    input logic clk_ram[1:0]            ,
    input logic [1:0]wea                ,
    input logic [13:0]addra[1:0]        ,
    input logic signed[31:0]dina[1:0]   ,
    input logic [13:0]addrb[1:0]        ,
    output logic signed[31:0]doutb[1:0]     
    );
    
////ÊµÀý»¯RAM
//ram_0 u_ram_0(
//  .clka(clk_ram[0]),    // input wire clka
//  .wea(wea[0]),      // input wire [0 : 0] wea
//  .addra(addra[0][6:0]),  // input wire [6 : 0] addra
//  .dina(dina[0]),    // input wire [15 : 0] dina
//  .clkb(clk_ram[0]),    // input wire clkb
//  .addrb(addrb[0][6:0]),  // input wire [6 : 0] addrb
//  .doutb(doutb[0])  // output wire [15 : 0] doutb
//);    
activation_ram u_activation_ram (
  .clka(clk_ram[1]),    // input wire clka
  .wea(wea[1]),      // input wire [0 : 0] wea
  .addra(addra[1]),  // input wire [13 : 0] addra
  .dina(dina[1][15:0]),    // input wire [15 : 0] dina
  .clkb(clk_ram[1]),    // input wire clkb
  .addrb(addrb[1]),  // input wire [13 : 0] addrb
  .doutb(doutb[1][15:0])  // output wire [15 : 0] doutb
);

average_ram u_average_ram (
  .clka(clk_ram[0]),    // input wire clka
  .wea(wea[0]),      // input wire [0 : 0] wea
  .addra(addra[0][8:0]),  // input wire [8 : 0] addra
  .dina(dina[0]),    // input wire [31 : 0] dina
  .clkb(clk_ram[0]),    // input wire clkb
  .addrb(addrb[0][8:0]),  // input wire [8 : 0] addrb
  .doutb(doutb[0])  // output wire [31 : 0] doutb
);

endmodule
