`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/07 17:06:00
// Design Name: 
// Module Name: rom_array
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


module rom_array(
    input logic clk[10:0],
    input logic [13 : 0] addrb[10:0],
    output logic signed[15 : 0] doutb[10:0]
    );
//// ROM ≤‚ ‘
//rom_488_test u_rom_488_test (
//  .clka(clk[18]),    // input wire clka
//  .addra(addrb[18][8:0]),  // input wire [8 : 0] addra
//  .douta(doutb[18])  // output wire [15 : 0] douta
//);

// ROM ≥ı ºªØ   
logic signed [8 : 0]rom_weight_doutb;
assign doutb[0] = {{7{rom_weight_doutb[8]}},{rom_weight_doutb}};
rom_weight u_rom_weight (
  .clka(clk[0]),    // input wire clka
  .addra(addrb[0]),  // input wire [13 : 0] addra
  .douta(rom_weight_doutb)  // output wire [8 : 0] douta
);

fir_abr_pre u_fir_abr_pre (
  .clka(clk[1]),    // input wire clka
  .addra(addrb[1][4:0]),  // input wire [4 : 0] addra
  .douta(doutb[1])  // output wire [15 : 0] douta
);
    
rom_abr_fir_bd u_rom_abr_fir_bd (
  .clka(clk[2]),    // input wire clka
  .addra(addrb[2][5:0]),  // input wire [5 : 0] addra
  .douta(doutb[2])  // output wire [15 : 0] douta
);

fir_38 u_fir_38 (
  .clka(clk[3]),    // input wire clka
  .addra(addrb[3][4:0]),  // input wire [4 : 0] addra
  .douta(doutb[3])  // output wire [15 : 0] douta
);

fir_40 u_fir_40 (
  .clka(clk[4]),    // input wire clka
  .addra(addrb[4][4:0]),  // input wire [4 : 0] addra
  .douta(doutb[4])  // output wire [15 : 0] douta
);

fir_42 u_fir_42 (
  .clka(clk[5]),    // input wire clka
  .addra(addrb[5][4:0]),  // input wire [4 : 0] addra
  .douta(doutb[5])  // output wire [15 : 0] douta
);

dft_36hz u_dft_36hz (
  .clka(clk[6]),    // input wire clka
  .addra(addrb[6][9:0]),  // input wire [9 : 0] addra
  .douta(doutb[6])  // output wire [15 : 0] douta
);  

dft_38hz u_dft_38hz (
  .clka(clk[7]),    // input wire clka
  .addra(addrb[7][9:0]),  // input wire [9 : 0] addra
  .douta(doutb[7])  // output wire [15 : 0] douta
);

dft_40hz u_dft_40hz (
  .clka(clk[8]),    // input wire clka
  .addra(addrb[8][9:0]),  // input wire [9 : 0] addra
  .douta(doutb[8])  // output wire [15 : 0] douta
);

dft_42hz u_dft_42hz (
  .clka(clk[9]),    // input wire clka
  .addra(addrb[9][9:0]),  // input wire [9 : 0] addra
  .douta(doutb[9])  // output wire [15 : 0] douta
);

dft_44hz u_dft_44hz (
  .clka(clk[10]),    // input wire clka
  .addra(addrb[10][9:0]),  // input wire [9 : 0] addra
  .douta(doutb[10])  // output wire [15 : 0] douta
);

endmodule