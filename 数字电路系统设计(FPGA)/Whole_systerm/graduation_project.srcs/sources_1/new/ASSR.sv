`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/12/04 16:56:46
// Design Name: 
// Module Name: ABR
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


module ASSR(
    input logic DFT_clk                 ,
    input logic DFT_rst_n               ,
    input logic DFT_rst_n_crl           ,// pipeline
    input logic DFT_en                  ,
    
    input logic [11:0]DFT_len_of_num    ,

    output logic [2:0]DFT_len_of_num_o  ,
    
    output logic DFT_write_en           ,
    output logic DFT_hold               ,
    
    input logic  [13:0]DFT_addra_header[1:0] ,
    output logic [13:0]DFT_addra[1:0]        ,

    output logic DFT_mode                   ,
    
    input logic DFT_last                    ,
    
    input logic signed [31:0]DFT_dft_Real   ,
    input logic signed [31:0]DFT_dft_Imaginary,
    output logic [64:0]DFT_last_dft        ,
    
    output logic DFT_finish
    );

DFT u_DFT(
    .clk(DFT_clk)                       ,
    .rst_n(DFT_rst_n)                   ,
    .rst_n_crl(DFT_rst_n_crl)           ,// pipeline
    .en(DFT_en)                         ,
    .len_of_num(DFT_len_of_num)         ,

    .len_of_num_o(DFT_len_of_num_o)     ,  

    .write_en(DFT_write_en)             ,
    .hold(DFT_hold)                     ,
    
    .addra_header(DFT_addra_header)     ,
    .addra(DFT_addra)                   ,
    
    .mode(DFT_mode)                     ,
    
    .last(DFT_last)                     ,
    
    .dft_Real(DFT_dft_Real)             ,
    .dft_Imaginary(DFT_dft_Imaginary)   ,
    .last_dft(DFT_last_dft),
    .finish(DFT_finish)
    );    
 
endmodule