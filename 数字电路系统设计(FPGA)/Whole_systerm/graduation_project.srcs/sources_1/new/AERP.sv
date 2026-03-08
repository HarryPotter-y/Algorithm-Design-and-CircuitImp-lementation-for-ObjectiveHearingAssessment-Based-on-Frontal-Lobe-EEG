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

// relu find_peak self_check sigmoid maxpooling peak_choose void_conv conv upsample
module AERP(
    // corr
    input logic corr_clk                 ,
    input logic corr_rst_n               ,
    input logic corr_rst_n_crl           ,// pipeline
    input logic corr_en                  ,
    input logic [11:0]corr_len_of_coff   ,
    input logic [11:0]corr_len_of_num    ,
        
    output logic [2:0]corr_len_of_num_o  ,
    
    input logic corr_wea                 ,
    input logic signed [31:0]corr_corr_data    ,
    output logic signed[9:0] corr_max_index  ,
    output logic signed[9:0] corr_max_index_final  ,
    
    output logic corr_write_en           ,
    output logic corr_hold               ,
    
    input logic  [13:0]corr_addra_header[1:0] ,
    output logic [13:0]corr_addra[1:0]        ,
    
//    input logic [13:0]corr_out_address_header,
    
    output logic corr_mode                   ,
    
    input logic corr_last                    ,
    output logic corr_finish
    
    // corr_check

    
//    output logic [7:0]corr_check_average_time  ,
//    output logic [4:0]corr_check_level         ,
//    output logic corr_check_hold               ,
//    output logic corr_check_last               ,
//    output logic corr_check_finish    
    );

corr u_corr
(
    .clk(corr_clk)                   ,
    .rst_n(corr_rst_n)               ,
    .rst_n_crl(corr_rst_n_crl)       ,// pipeline
    .en(corr_en)                     ,
    .len_of_coff(corr_len_of_coff)   ,
    .len_of_num(corr_len_of_num)     ,
        
    .len_of_num_o(corr_len_of_num_o) ,

    .wea(corr_wea)                   ,
    .corr_data(corr_corr_data)       ,
    .max_index(corr_max_index)       ,
    .max_index_final(corr_max_index_final),
    .write_en(corr_write_en)         ,
    .hold(corr_hold)                 ,
    
    .addra_header(corr_addra_header) ,
    .addra(corr_addra)               ,
    
//    .out_address_header(corr_out_address_header) ,
    
    .mode(corr_mode)                 ,
    
    .last(corr_last)                 ,
    .finish(corr_finish)
    );    
    
//logic corr_check_clk                 ;
//logic corr_check_rst_n               ;
//logic corr_check_rst_n_crl           ;// pipeline
//logic corr_check_en                  ;
//logic signed [9:0] corr_check_max_index;

//assign corr_check_clk = corr_clk;
//assign corr_check_rst_n = corr_rst_n;
//assign corr_check_rst_n_crl = corr_rst_n_crl;
//assign corr_check_en = corr_last;
//assign corr_check_max_index = corr_max_index;
//corr_check u_corr_check
//(
//    .clk(corr_check_clk)                        ,
//    .rst_n(corr_check_rst_n)                    ,
//    .rst_n_crl(corr_check_rst_n_crl)            ,// pipeline
//    .en(corr_check_en)                          ,
//    .max_index(corr_check_max_index)            ,
    
//    .average_time(corr_check_average_time)      ,
//    .level(corr_check_level)                    ,
//    .hold(corr_check_hold)                      ,
//    .last(corr_check_last)                      ,
//    .finish(corr_check_finish)
//    );
    
endmodule