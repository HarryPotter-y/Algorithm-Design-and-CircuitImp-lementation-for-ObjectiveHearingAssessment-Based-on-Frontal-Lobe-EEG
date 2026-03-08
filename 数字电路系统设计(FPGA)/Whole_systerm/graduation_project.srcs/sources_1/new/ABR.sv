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
module ABR(
    input logic relu_clk                 ,
    input logic relu_rst_n               ,
    input logic relu_rst_n_crl           ,// pipeline
    input logic relu_en                  ,
    
    input logic [10:0]relu_len           ,
    input logic [13:0]relu_addra_header   ,
    input logic [13:0]relu_addrb_header   ,
    
    output logic relu_wea                ,
    output logic [13:0]relu_addra         ,
    output logic signed[15:0]relu_dina   ,
    output logic [13:0]relu_addrb         ,
    input logic signed[15:0]relu_doutb   ,
    
    output logic relu_last   ,
    
    input logic Find_peak_clk                 ,
    input logic Find_peak_rst_n               ,
    input logic Find_peak_rst_n_crl           ,// pipeline
    input logic Find_peak_en                  ,
    
    input logic [11:0]Find_peak_len           ,

    input logic [13:0]Find_peak_addra_header   ,
    input logic [13:0]Find_peak_addrb_header   ,
    
    output logic Find_peak_wea                ,
    output logic [13:0]Find_peak_addra        ,
    output logic signed[15:0]Find_peak_dina   ,
    output logic [13:0]Find_peak_addrb        ,
    input logic signed[15:0]Find_peak_doutb   ,
    
    output logic [11:0]Find_peak_peak_len      , 
    
    output logic Find_peak_last   ,
    
    input logic self_check_clk                 ,
    input logic self_check_rst_n               ,
    input logic self_check_rst_n_crl           ,// pipeline
    input logic self_check_en                  ,
    
    input logic [7:0] self_check_index_1_last ,
    input logic [7:0] self_check_index_2_last ,
    input logic [7:0] self_check_index_3_last ,
    
    output logic self_check_last              ,
    output logic self_check_accept      ,
    
    input logic sigmoid_clk                 ,
    input logic sigmoid_rst_n               ,
    input logic sigmoid_rst_n_crl           ,// pipeline
    input logic sigmoid_en                  ,
    
    input logic [10:0]sigmoid_len           ,

    input logic [13:0]sigmoid_addra_header   ,
    input logic [13:0]sigmoid_addrb_header   ,
    
    output logic sigmoid_wea                ,
    output logic [13:0]sigmoid_addra         ,
    output logic signed[15:0]sigmoid_dina   ,
    output logic [13:0]sigmoid_addrb         ,
    input logic signed[15:0]sigmoid_doutb   ,
    
    output logic sigmoid_last,
    
    input logic Peak_choice_clk                 ,
    input logic Peak_choice_rst_n               ,
    input logic Peak_choice_rst_n_crl           ,// pipeline
    input logic Peak_choice_en                  ,

    input logic [13:0]Peak_choice_addrb_header  ,
    output logic [13:0]Peak_choice_addrb        ,
    input logic signed[15:0]Peak_choice_doutb   ,
    
    input logic [11:0]Peak_choice_peak_len      , 
    
    output logic [7:0] Peak_choice_index_1_last ,
    output logic [7:0] Peak_choice_index_2_last ,
    output logic [7:0] Peak_choice_index_3_last ,
    
    output logic Peak_choice_last,
    
    input logic max_pooling_clk                 ,
    input logic max_pooling_rst_n               ,
    input logic max_pooling_rst_n_crl           ,// pipeline
    input logic max_pooling_en                  ,
    
    input logic [13:0]max_pooling_addra_header   ,
    input logic [13:0]max_pooling_addrb_header   ,
    input logic [10:0]max_pooling_len            ,
    
    output logic max_pooling_wea                 ,
    output logic [13:0]max_pooling_addra         ,
    output logic signed[15:0]max_pooling_dina    ,
    output logic [13:0]max_pooling_addrb         ,
    input logic signed[15:0]max_pooling_doutb    ,
    
    output logic max_pooling_last     ,
    
    input logic upsample_clk                 ,
    input logic upsample_rst_n               ,
    input logic upsample_rst_n_crl           ,// pipeline
    input logic upsample_en                  ,
    
    input logic [11:0]upsample_len           ,
    
    input logic [13:0]upsample_addra_header  ,
    input logic [13:0]upsample_addrb_header  ,
    
    output logic upsample_wea                ,
    output logic [13:0]upsample_addra         ,
    output logic signed[15:0]upsample_dina   ,
    output logic [13:0]upsample_addrb         ,
    input logic signed[15:0]upsample_doutb   ,
    
//    output logic [2:0]upsample_time ,
    output logic upsample_last           ,
    
    input logic conv_clk                 ,
    input logic conv_rst_n               ,
    input logic conv_rst_n_crl           ,// pipeline
    input logic conv_en                  ,
    
    input logic conv_wea ,
    
    input logic [11:0]conv_len_of_coff   ,
    input logic [11:0]conv_len_of_num    ,
    input logic [5:0] conv_in_ch_num     ,
    input logic [5:0] conv_out_ch_num    ,
    output logic [2:0]conv_len_of_num_o  ,
    input logic [7:0] conv_offset_num    ,// 其实就是数据长度128 64 32
    
    input logic [3:0]conv_reduce_width_in,
    output logic [3:0]conv_reduce_width_out  ,
    
    output logic conv_write_en           ,
    output logic conv_hold               ,
    
    input logic  [13:0]conv_addra_header[1:0] ,
    output logic [13:0]conv_addra[1:0]        ,
    
    input logic [13:0]conv_out_address_header,
    output logic [13:0]conv_out_address_o    ,
    
    output logic conv_mode                   ,
    
    input logic conv_last                    ,
    output logic conv_finish    ,
    
    input logic conv_1d_clk                 ,
    input logic conv_1d_rst_n               ,
    input logic conv_1d_rst_n_crl           ,// pipeline
    input logic conv_1d_en                  ,
    
    input logic conv_1d_wea ,
    
    input logic [11:0]conv_1d_len_of_coff   ,
    input logic [11:0]conv_1d_len_of_num    ,
    input logic [5:0] conv_1d_in_ch_num     ,
    input logic [5:0] conv_1d_out_ch_num    ,
    output logic [2:0]conv_1d_len_of_num_o  ,
    input logic [7:0] conv_1d_offset_num    ,// 其实就是数据长度128 64 32
    
    input logic [3:0]conv_1d_reduce_width_in,
    output logic [3:0]conv_1d_reduce_width_out  ,
    
    output logic conv_1d_write_en           ,
    output logic conv_1d_hold               ,
    
    input logic  [13:0]conv_1d_addra_header[1:0] ,
    output logic [13:0]conv_1d_addra[1:0]        ,
    
    input logic [13:0]conv_1d_out_address_header,
    output logic [13:0]conv_1d_out_address_o    ,
    
    output logic conv_1d_mode                   ,
    
    input logic conv_1d_last                    ,
    output logic conv_1d_finish                 ,

    input logic void_conv_clk                 ,
    input logic void_conv_rst_n               ,
    input logic void_conv_rst_n_crl           ,// pipeline
    input logic void_conv_en                  ,
    
    input logic void_conv_wea                 ,
    
    input logic [11:0]void_conv_len_of_coff   ,
    input logic [11:0]void_conv_len_of_num    ,
    input logic [5:0] void_conv_in_ch_num     ,
    input logic [5:0] void_conv_out_ch_num    ,
    output logic [2:0]void_conv_len_of_num_o  ,
    input logic [7:0] void_conv_offset_num    ,// 其实就是数据长度128 64 32
    
    input logic [3:0]void_conv_reduce_width_in,
    output logic [3:0]void_conv_reduce_width_out  ,
    
    output logic void_conv_write_en           ,
    output logic void_conv_hold               ,
    
    input logic  [13:0]void_conv_addra_header[1:0] ,
    output logic [13:0]void_conv_addra[1:0]        ,
    
    input logic [13:0]void_conv_out_address_header,
    output logic [13:0]void_conv_out_address_o    ,
    
    output logic void_conv_mode                   ,
    
    input logic void_conv_last                    ,
    output logic void_conv_finish                 ,
    
    input logic Find_Local_maximum_clk                 ,
    input logic Find_Local_maximum_rst_n               ,
    input logic Find_Local_maximum_rst_n_crl           ,// pipeline
    input logic Find_Local_maximum_en                  ,
    
    input logic [11:0]Find_Local_maximum_len           ,

    input logic [13:0]Find_Local_maximum_addra_header   ,
    input logic [13:0]Find_Local_maximum_addrb_header   ,
    
    output logic Find_Local_maximum_wea                ,
    output logic [13:0]Find_Local_maximum_addra        ,
    output logic signed[15:0]Find_Local_maximum_dina   ,
    output logic [13:0]Find_Local_maximum_addrb        ,
    input logic signed[15:0]Find_Local_maximum_doutb   ,
    
    output logic [11:0]Find_Local_maximum_peak_len      , 
    
    output logic Find_Local_maximum_last,
    
    input logic output_io_clk                 ,
    input logic output_io_rst_n               ,
    input logic output_io_rst_n_crl           ,// pipeline
    input logic output_io_en                  ,

    input logic [7:0] output_io_index_1_last ,
    input logic [7:0] output_io_index_2_last ,
    input logic [7:0] output_io_index_3_last ,
    
    output logic [7:0] output_io_inde_last ,
    output logic output_io_last,
    
    input logic debug     
    );

relu u_relu(
    .clk(relu_clk)      ,
    .rst_n(relu_rst_n)  ,
    .rst_n_crl(relu_rst_n_crl)  ,// pipeline
    .en(relu_en)                ,
    
    .len(relu_len)              ,
    .addra_header(relu_addra_header)   ,
    .addrb_header(relu_addrb_header)   ,
    
    .wea(relu_wea)              ,
    .addra(relu_addra)          ,
    .dina(relu_dina)            ,
    .addrb(relu_addrb)          ,
    .doutb(relu_doutb)          ,
    
    .last(relu_last)   
    );


Find_peak u_Find_peak(
    .clk(Find_peak_clk)     ,
    .rst_n(Find_peak_rst_n) ,
    .rst_n_crl(Find_peak_rst_n_crl) ,// pipeline
    .en(Find_peak_en)               ,
    
    .len(Find_peak_len)             ,
    
    .addra_header(Find_peak_addra_header)   ,
    .addrb_header(Find_peak_addrb_header)   ,
    
    .wea(Find_peak_wea)     ,
    .addra(Find_peak_addra) ,
    .dina(Find_peak_dina)   ,
    .addrb(Find_peak_addrb) ,
    .doutb(Find_peak_doutb) ,
    
    .peak_len(Find_peak_peak_len)   , 
    
    .last(Find_peak_last)   
    );    

Find_Local_maximum u_Find_Local_maximum(
    .clk(Find_Local_maximum_clk)                 ,
    .rst_n(Find_Local_maximum_rst_n)               ,
    .rst_n_crl(Find_Local_maximum_rst_n_crl)           ,// pipeline
    .en(Find_Local_maximum_en)                  ,
    
    .len(Find_Local_maximum_len)           ,

    .addra_header(Find_Local_maximum_addra_header)   ,
    .addrb_header(Find_Local_maximum_addrb_header)   ,
    
    .wea(Find_Local_maximum_wea)        ,
    .addra(Find_Local_maximum_addra)    ,
    .dina(Find_Local_maximum_dina)      ,
    .addrb(Find_Local_maximum_addrb)    ,
    .doutb(Find_Local_maximum_doutb)    ,
    
    .peak_len(Find_Local_maximum_peak_len)      , 
    
    .last(Find_Local_maximum_last)   
    );

self_check u_self_check(
    .clk(self_check_clk)                 ,
    .rst_n(self_check_rst_n)                ,
    .rst_n_crl(self_check_rst_n_crl)            ,// pipeline
    .en(self_check_en)                   ,
    
    .index_1_last(self_check_index_1_last)  ,
    .index_2_last(self_check_index_2_last)  ,
    .index_3_last(self_check_index_3_last)  ,
    
    .debug(debug),
    .last(self_check_last)               ,
    .accept(self_check_accept) 
    );   

 
sigmoid u_sigmoid(
    .clk(sigmoid_clk)               ,
    .rst_n(sigmoid_rst_n)           ,
    .rst_n_crl(sigmoid_rst_n_crl)   ,// pipeline
    .en(sigmoid_en) ,
    
    .len(sigmoid_len)               ,

    .addra_header(sigmoid_addra_header)   ,
    .addrb_header(sigmoid_addrb_header)   ,
    
    .wea(sigmoid_wea)               ,
    .addra(sigmoid_addra)           ,
    .dina(sigmoid_dina)             ,
    .addrb(sigmoid_addrb)           ,
    .doutb(sigmoid_doutb)           ,
    
    .last(sigmoid_last)   
    );    

Peak_choice u_Peak_choice(
    .clk(Peak_choice_clk)                 ,
    .rst_n(Peak_choice_rst_n)               ,
    .rst_n_crl(Peak_choice_rst_n_crl)           ,// pipeline
    .en(Peak_choice_en)                  ,
    
    .addrb_header(Peak_choice_addrb_header),
    .addrb(Peak_choice_addrb)        ,
    .doutb(Peak_choice_doutb)   ,
    
    .peak_len(Peak_choice_peak_len)      , 
    
    .index_1_last(Peak_choice_index_1_last) ,
    .index_2_last(Peak_choice_index_2_last) ,
    .index_3_last(Peak_choice_index_3_last) ,
    
    .last(Peak_choice_last)   
    );

max_pooling u_max_pooling(
    .clk(max_pooling_clk)                ,
    .rst_n(max_pooling_rst_n)            ,
    .rst_n_crl(max_pooling_rst_n_crl)    ,// pipeline
    .en(max_pooling_en)                  ,
    
    .addra_header(max_pooling_addra_header)   ,
    .addrb_header(max_pooling_addrb_header)   ,
    .len(max_pooling_len)       ,
    
    .wea(max_pooling_wea)       ,
    .addra(max_pooling_addra)   ,
    .dina(max_pooling_dina)     ,
    .addrb(max_pooling_addrb)   ,
    .doutb(max_pooling_doutb)   ,
    
    .last(max_pooling_last)   
    );    

upsample u_upsample(
    .clk(upsample_clk)             ,
    .rst_n(upsample_rst_n)         ,
    .rst_n_crl(upsample_rst_n_crl) ,// pipeline
    .en(upsample_en)               ,
    
    .len(upsample_len)           ,
    
    .addra_header(upsample_addra_header)  ,
    .addrb_header(upsample_addrb_header)  ,
    
    .wea(upsample_wea)     ,
    .addra(upsample_addra) ,
    .dina(upsample_dina)   ,
    .addrb(upsample_addrb) ,
    .doutb(upsample_doutb) ,
    
    .last(upsample_last)   
    );

conv u_conv
(
    .clk(conv_clk)                 ,
    .rst_n(conv_rst_n)               ,
    .rst_n_crl(conv_rst_n_crl)           ,// pipeline
    .en(conv_en)                  ,
    
    .wea(conv_wea) ,
    
    .len_of_coff(conv_len_of_coff)   ,
    .len_of_num(conv_len_of_num)    ,
    .in_ch_num(conv_in_ch_num)     ,
    .out_ch_num(conv_out_ch_num)    ,
    .len_of_num_o(conv_len_of_num_o)  ,
    .offset_num(conv_offset_num)    ,// 其实就是数据长度128 64 32
    
    .reduce_width_in(conv_reduce_width_in),
    .reduce_width_out(conv_reduce_width_out)  ,
    
    .write_en(conv_write_en)           ,
    .hold(conv_hold)               ,
    
    .addra_header(conv_addra_header) ,
    .addra(conv_addra)        ,
    
    .out_address_header(conv_out_address_header),
    .out_address_o(conv_out_address_o)    ,
    
    .mode(conv_mode)                   ,
    
    .last(conv_last)                    ,
    .finish(conv_finish)
    )   ;

conv_1d u_conv_1d
(
    .clk(conv_1d_clk)                 ,
    .rst_n(conv_1d_rst_n)               ,
    .rst_n_crl(conv_1d_rst_n_crl)           ,// pipeline
    .en(conv_1d_en)                  ,
    
    .wea(conv_1d_wea) ,
    
    .len_of_coff(conv_1d_len_of_coff)   ,
    .len_of_num(conv_1d_len_of_num)    ,
    .in_ch_num(conv_1d_in_ch_num)     ,
    .out_ch_num(conv_1d_out_ch_num)    ,
    .len_of_num_o(conv_1d_len_of_num_o)  ,
    .offset_num(conv_1d_offset_num)    ,// 其实就是数据长度128 64 32
    
    .reduce_width_in(conv_1d_reduce_width_in),
    .reduce_width_out(conv_1d_reduce_width_out)  ,
    
    .write_en(conv_1d_write_en)           ,
    .hold(conv_1d_hold)               ,
    
    .addra_header(conv_1d_addra_header),
    .addra(conv_1d_addra)       ,
    
    .out_address_header(conv_1d_out_address_header),
    .out_address_o(conv_1d_out_address_o)    ,
    
    .mode(conv_1d_mode)                   ,
    
    .last(conv_1d_last)                    ,
    .finish(conv_1d_finish)
    )   ;

void_conv u_void_conv

(
    .clk(void_conv_clk)                     ,
    .rst_n(void_conv_rst_n)                 ,
    .rst_n_crl(void_conv_rst_n_crl)         ,// pipeline
    .en(void_conv_en)                       ,
    
    .wea(void_conv_wea)                     ,
    
    .len_of_coff(void_conv_len_of_coff)     ,
    .len_of_num(void_conv_len_of_num)       ,
    .in_ch_num(void_conv_in_ch_num)         ,
    .out_ch_num(void_conv_out_ch_num)       ,
    .len_of_num_o(void_conv_len_of_num_o)   ,
    .offset_num(void_conv_offset_num)       ,// 其实就是数据长度128 64 32
    
    .reduce_width_in(void_conv_reduce_width_in)     ,
    .reduce_width_out(void_conv_reduce_width_out)   ,
    
    .write_en(void_conv_write_en)           ,
    .hold(void_conv_hold)                   ,
    
    .addra_header(void_conv_addra_header)   ,
    .addra(void_conv_addra)                 ,
    
    .out_address_header(void_conv_out_address_header)   ,
    .out_address_o(void_conv_out_address_o)             ,
    
    .mode(void_conv_mode)   ,
    
    .last(void_conv_last)   ,
    .finish(void_conv_finish)
    )   ;

output_io u_output_io(
    .clk(output_io_clk)                 ,
    .rst_n(output_io_rst_n)               ,
    .rst_n_crl(output_io_rst_n_crl)           ,// pipeline
    .en(output_io_en)                  ,

    .index_1_last(output_io_index_1_last) ,
    .index_2_last(output_io_index_2_last) ,
    .index_3_last(output_io_index_3_last) ,
    
    .inde_last(output_io_inde_last) ,
    .last(output_io_last)
    );
     
endmodule
