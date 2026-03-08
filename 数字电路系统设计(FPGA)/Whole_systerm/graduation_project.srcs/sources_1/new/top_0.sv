`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/12/04 20:27:43
// Design Name: 
// Module Name: top_0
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


module top_0(
    input logic clk         ,
    input logic clk_200     ,
    input logic reset_n     ,
    input logic [3:0]mode   ,// 1 ABR一三五波检测; 2 ABR阈值检测; 3 38HZ; 4 40HZ; 5 42HZ;
    
    input logic en          ,
    input logic fir_en      ,
    input logic minmax_en   ,
    
    input logic average_en_ctl  ,
    // AERP
    output logic [5:0]db_level  ,
    output logic AERP_FINISH,
    input logic signed[12:0]average_average_time_AERP_1   ,
    input logic signed[12:0]average_average_time_AERP_2   ,
    // ASSR
    output logic [4:0]db_level_ASSR ,
    output logic ASSR_FINISH        ,
    input logic signed[12:0]average_average_time_ASSR   ,
    // ABR
    output logic [7:0] Peak_choice_index_1_last ,
    output logic [7:0] Peak_choice_index_2_last ,
    output logic [7:0] Peak_choice_index_3_last ,
    output logic ABR_FINISH                     ,
    input logic signed[12:0]average_average_time_ABR   ,
    
    output logic [8:0]average_addrb_spi ,// 读出数据地址
    input signed[15:0]average_doutb_spi ,// 读出数据
    output logic average_finish         ,
    output logic average_last           ,
    
    // just for debug
    output logic ASSR_first_finish,
    output logic AERP_first_finish,
    output logic AERP_first_finish_next,
    output logic [4:0]corr_average_time,
    input logic debug,
    
    output logic [64:0]DFT_last_dft     ,
    output logic [64:0]DFT_last_dft_1   ,
    output logic [64:0]DFT_last_dft_2   ,
    
    input logic [4:0]corr_average_time_in,
    input logic [7:0] corr_max_index_final_in
       

//    output logic fir_ram_0_wea                     ,
//    output logic [8 : 0] fir_ram_0_addra           ,
//    output logic signed [31 : 0] fir_ram_0_dina    
    );

logic rom_array_clk[10:0];
logic [13 : 0] rom_array_addrb[10:0];
logic signed[15 : 0] rom_array_doutb[10:0];

rom_array u_rom_array(
    .clk(rom_array_clk)     ,
    .addrb(rom_array_addrb) ,
    .doutb(rom_array_doutb)
    );

logic average_ram_clka          ;
logic [0 : 0] average_ram_wea   ;
logic [8 : 0] average_ram_addra ;
logic signed[31 : 0] average_ram_dina ;
logic average_ram_clkb          ;
logic [8 : 0] average_ram_addrb ;
logic signed[31 : 0] average_ram_doutb;
assign average_ram_clka = clk   ;
assign average_ram_clkb = clk   ;
average_ram u_average_ram (
  .clka(average_ram_clka),    // input wire clka
  .wea(average_ram_wea),      // input wire [0 : 0] wea
  .addra(average_ram_addra),  // input wire [8 : 0] addra
  .dina(average_ram_dina),    // input wire [31 : 0] dina
  .clkb(average_ram_clkb),    // input wire clkb
  .addrb(average_ram_addrb),  // input wire [8 : 0] addrb
  .doutb(average_ram_doutb)  // output wire [31 : 0] doutb
);

logic average_ram_1_clka                ;
logic [0 : 0] average_ram_1_wea         ;
logic [8 : 0] average_ram_1_addra       ;
logic signed[31 : 0] average_ram_1_dina ;
logic average_ram_1_clkb                ;
//assign average_ram_1_clkb = clk         ;
logic [8 : 0] average_ram_1_addrb       ;
logic signed[31 : 0] average_ram_1_doutb;

always_comb begin
    if(mode == 'd2)begin
        average_ram_1_clka = clk         ;
        average_ram_1_clkb = clk         ;
    end
    else begin
        average_ram_1_clka = 0         ;
        average_ram_1_clkb = 0         ;        
    end
end

average_ram_1 u_average_ram_1 (
  .clka(average_ram_1_clka),    // input wire clka
  .wea(average_ram_1_wea),      // input wire [0 : 0] wea
  .addra(average_ram_1_addra),  // input wire [8 : 0] addra
  .dina(average_ram_1_dina),    // input wire [31 : 0] dina
  .clkb(average_ram_1_clkb),    // input wire clkb
  .addrb(average_ram_1_addrb),  // input wire [8 : 0] addrb
  .doutb(average_ram_1_doutb)  // output wire [31 : 0] doutb
);


logic average_ram_2_clka;
logic [0 : 0] average_ram_2_wea;
logic [8 : 0] average_ram_2_addra;
logic signed[31 : 0] average_ram_2_dina;
logic average_ram_2_clkb;
logic [8 : 0] average_ram_2_addrb;
logic signed[31 : 0] average_ram_2_doutb;

always_comb begin
    if(mode == 'd2)begin
        average_ram_2_clka = clk         ;
        average_ram_2_clkb = clk         ;
    end
    else begin
        average_ram_2_clka = 0         ;
        average_ram_2_clkb = 0         ;        
    end
end

average_ram_2 u_average_ram_2 (
  .clka(average_ram_2_clka),    // input wire clka
  .wea(average_ram_2_wea),      // input wire [0 : 0] wea
  .addra(average_ram_2_addra),  // input wire [8 : 0] addra
  .dina(average_ram_2_dina),    // input wire [31 : 0] dina
  .clkb(average_ram_2_clkb),    // input wire clkb
  .addrb(average_ram_2_addrb),  // input wire [8 : 0] addrb
  .doutb(average_ram_2_doutb)  // output wire [31 : 0] doutb
);


logic fir_ram_0_clka                    ;
assign fir_ram_0_clka = clk             ;
logic fir_ram_0_wea                     ;
logic [8 : 0] fir_ram_0_addra           ;
logic signed [31 : 0] fir_ram_0_dina    ;
logic fir_ram_0_clkb                    ;
assign fir_ram_0_clkb = clk             ;
logic [8 : 0]fir_ram_0_addrb            ;
logic signed [31 : 0] fir_ram_0_doutb   ;
fir_ram_0 u_fir_ram_0 (
  .clka(fir_ram_0_clka),    // input wire clka
  .wea(fir_ram_0_wea),      // input wire [0 : 0] wea
  .addra(fir_ram_0_addra),  // input wire [8 : 0] addra
  .dina(fir_ram_0_dina),    // input wire [31 : 0] dina
  .clkb(fir_ram_0_clkb),    // input wire clkb
  .addrb(fir_ram_0_addrb),  // input wire [8 : 0] addrb
  .doutb(fir_ram_0_doutb)  // output wire [31 : 0] doutb
);


logic fir_ram_1_clka                    ;
assign fir_ram_1_clka = clk             ;
logic fir_ram_1_wea                     ;
logic [8 : 0] fir_ram_1_addra           ;
logic signed [31 : 0] fir_ram_1_dina    ;
logic fir_ram_1_clkb                    ;
assign fir_ram_1_clkb = clk             ;
logic [8 : 0]fir_ram_1_addrb            ;
logic signed [31 : 0] fir_ram_1_doutb   ;
fir_ram_1 u_fir_ram_1 (
  .clka(fir_ram_1_clka),    // input wire clka
  .wea(fir_ram_1_wea),      // input wire [0 : 0] wea
  .addra(fir_ram_1_addra),  // input wire [8 : 0] addra
  .dina(fir_ram_1_dina),    // input wire [31 : 0] dina
  .clkb(fir_ram_1_clkb),    // input wire clkb
  .addrb(fir_ram_1_addrb),  // input wire [8 : 0] addrb
  .doutb(fir_ram_1_doutb)  // output wire [31 : 0] doutb
);


logic fir_ram_2_clka                    ;
logic fir_ram_2_wea                     ;
logic [8 : 0] fir_ram_2_addra           ;
logic signed [31 : 0] fir_ram_2_dina    ;
logic fir_ram_2_clkb                    ;
logic [8 : 0]fir_ram_2_addrb            ;
logic signed [31 : 0] fir_ram_2_doutb   ;

always_comb begin
    if(mode == 'd2)begin
        fir_ram_2_clka = clk;
        fir_ram_2_clkb = clk;
    end
    else begin
        fir_ram_2_clka = 0  ;
        fir_ram_2_clkb = 0  ;
    end
end

fir_ram_2 u_fir_ram_2 (
  .clka(fir_ram_2_clka),    // input wire clka
  .wea(fir_ram_2_wea),      // input wire [0 : 0] wea
  .addra(fir_ram_2_addra),  // input wire [8 : 0] addra
  .dina(fir_ram_2_dina),    // input wire [31 : 0] dina
  .clkb(fir_ram_2_clkb),    // input wire clkb
  .addrb(fir_ram_2_addrb),  // input wire [8 : 0] addrb
  .doutb(fir_ram_2_doutb)  // output wire [31 : 0] doutb
);


logic activation_ram_clka       ;
logic [0 : 0] activation_ram_wea;
logic [13 : 0] activation_ram_addra     ;
logic signed[15 : 0] activation_ram_dina;
logic activation_ram_clkb       ;
logic [13 : 0] activation_ram_addrb     ;
logic signed[15 : 0] activation_ram_doutb   ;
activation_ram u_activation_ram (
  .clka(activation_ram_clka),    // input wire clka
  .wea(activation_ram_wea),      // input wire [0 : 0] wea
  .addra(activation_ram_addra),  // input wire [13 : 0] addra
  .dina(activation_ram_dina),    // input wire [15 : 0] dina
  .clkb(activation_ram_clkb),    // input wire clkb
  .addrb(activation_ram_addrb),  // input wire [13 : 0] addrb
  .doutb(activation_ram_doutb)  // output wire [15 : 0] doutb
);

logic rst_n;
sync_async_reset u_sync_async_reset
(
    .clock(clk)         ,
    .reset_n(reset_n)   ,
    .rst_n(rst_n)
    );

logic PE_control_0_clk               ;
assign PE_control_0_clk = clk        ;
logic PE_control_0_en                ;
logic PE_control_0_rst_n             ;
assign PE_control_0_rst_n = rst_n    ;
logic PE_control_0_rst_n_crl         ;

logic PE_control_0_mode              ;
logic PE_control_0_hold                   ;
logic [13:0]PE_control_0_Head_address[1:0];
logic [11:0]PE_control_0_len              ;
logic [13:0]PE_control_0_out_address      ;
logic [3:0]PE_control_0_reduce_width      ;

logic [13:0]PE_control_0_addra_rom_ram_array             ;// 写入数据地址
logic signed[15:0]PE_control_0_dina_rom_ram_array        ;// 写入数据
logic PE_control_0_wea                                   ;
logic [13:0]PE_control_0_addrb_rom_ram_array_data        ;// 读出数据地址
logic [13:0]PE_control_0_addrb_rom_ram_array_weight      ;// 读出数据地址
logic signed[15:0]PE_control_0_doutb_rom_ram_array_data   ;// 读出数据
logic signed[15:0]PE_control_0_doutb_rom_ram_array_weight ;// 读出数据

logic PE_control_0_last ;

logic PE_control_0_corr ;
logic PE_control_0_dft  ;
logic PE_control_0_void_conv;
logic PE_control_0_fir;

logic signed [31:0]PE_control_0_corr_data;
logic signed [31:0]PE_control_0_dft_Real ;
logic signed [31:0]PE_control_0_dft_Imaginary;
// debug
logic signed[31:0]PE_control_0_sum_result;

PE_control_0 u_PE_control_0
(
    .clk(PE_control_0_clk)                      ,
    .en(PE_control_0_en)                        ,
    .rst_n(PE_control_0_rst_n)                  ,
    .rst_n_crl(PE_control_0_rst_n_crl)          ,
    
    .mode(PE_control_0_mode)                    ,
    .hold(PE_control_0_hold)                    ,
    .Head_address(PE_control_0_Head_address)    ,
    .len(PE_control_0_len)                      ,
    .out_address(PE_control_0_out_address)      ,
    .reduce_width(PE_control_0_reduce_width)    ,
    
    .addra_rom_ram_array(PE_control_0_addra_rom_ram_array)                      ,// 写入数据地址
    .dina_rom_ram_array(PE_control_0_dina_rom_ram_array)                        ,// 写入数据
    .wea(PE_control_0_wea)                                                      ,
    .addrb_rom_ram_array_data(PE_control_0_addrb_rom_ram_array_data)            ,// 读出数据地址
    .addrb_rom_ram_array_weight(PE_control_0_addrb_rom_ram_array_weight)        ,// 读出数据地址
    .doutb_rom_ram_array_data(PE_control_0_doutb_rom_ram_array_data)            ,// 读出数据
    .doutb_rom_ram_array_weight(PE_control_0_doutb_rom_ram_array_weight)        ,// 读出数据
    
    .last(PE_control_0_last)                    ,
    
    .corr(PE_control_0_corr)                    ,
    .dft(PE_control_0_dft)                      ,
    .void_conv(PE_control_0_void_conv)          ,
    .fir(PE_control_0_fir),
    
    .corr_data(PE_control_0_corr_data)          ,
    .dft_Real(PE_control_0_dft_Real)            ,
    .dft_Imaginary(PE_control_0_dft_Imaginary)  ,
    
    // debug
    .sum_result(PE_control_0_sum_result)
    );    

logic average_clk                 ;
logic average_rst_n               ;
logic average_rst_n_crl           ;// pipeline
logic average_en                  ;

logic signed[12:0]average_average_time   ;
logic [11:0]average_len             ;
logic [11:0]average_time_cnt        ;
logic average_Sum_up                ;
logic signed [15:0]average_num_1    ;

logic [8:0]average_addra_header  ;
logic [8:0]average_addrb_header  ;

logic average_wea               ;
logic [8:0]average_addra        ;
logic signed[31:0]average_dina  ;
logic [8:0]average_addrb        ;// 读出数据地址
logic signed[31:0]average_doutb ;// 读出数据

logic signed[15:0]average_min_data   ;
logic signed[15:0]average_max_data   ;

assign average_clk = clk            ;
assign average_rst_n = rst_n        ;

average u_average(
    .clk(average_clk)                   ,
    .rst_n(average_rst_n)               ,
    .rst_n_crl(average_rst_n_crl)       ,// pipeline
    .en(average_en)                     ,
    .en_ctl(average_en_ctl)             ,
    .average_time(average_average_time) ,
    .len(average_len)                   ,
    .Sum_up(average_Sum_up)             ,
    .num_1(average_num_1)               ,
    .average_time_cnt(average_time_cnt) ,
    
    .addrb_spi(average_addrb_spi)       ,// 读出数据地址
    .doutb_spi(average_doutb_spi)       ,// 读出数据
    
    .addra_header(average_addra_header)  ,
    .addrb_header(average_addrb_header)  ,
    
    .wea(average_wea)                   ,
    .addra(average_addra)               ,
    .dina(average_dina)                 ,
    .addrb(average_addrb)               ,// 读出数据地址
    .doutb(average_doutb)               ,// 读出数据
    
    .min_data(average_min_data)         ,// 读出数据
    .max_data(average_max_data)         ,// 读出数据
    
    .last(average_last)                         ,
    .finish(average_finish) 
    );    
    
   
    
    
logic minmax_16bit_signed_clk                 ;
assign minmax_16bit_signed_clk = clk          ;
logic minmax_16bit_signed_rst_n               ;
assign minmax_16bit_signed_rst_n = rst_n      ;
logic minmax_16bit_signed_rst_n_crl           ;// pipeline
logic minmax_16bit_signed_en                  ;
logic [11:0]minmax_16bit_signed_len           ;
logic signed[15:0]minmax_16bit_signed_min_data;// 读出数据
logic signed[15:0]minmax_16bit_signed_max_data;// 读出数据    

logic [8:0]minmax_16bit_signed_addra_header   ;
logic [8:0]minmax_16bit_signed_addrb_header   ;

logic minmax_16bit_signed_wea                ;
logic [8:0]minmax_16bit_signed_addra        ;
logic signed[31:0]minmax_16bit_signed_dina  ;
logic [8:0]minmax_16bit_signed_addrb        ;// 读出数据地址
logic signed[31:0]minmax_16bit_signed_doutb ;// 读出数据

logic minmax_16bit_signed_last  ;

minmax_16bit_signed u_minmax_16bit_signed(
    .clk(minmax_16bit_signed_clk)                       ,
    .rst_n(minmax_16bit_signed_rst_n)                   ,
    .rst_n_crl(minmax_16bit_signed_rst_n_crl)           ,// pipeline
    .en(minmax_16bit_signed_en)                         ,
    .len(minmax_16bit_signed_len)                       ,
    .min_data(minmax_16bit_signed_min_data)             ,// 读出数据
    .max_data(minmax_16bit_signed_max_data)             ,// 读出数据    

    .addra_header(minmax_16bit_signed_addra_header)     ,
    .addrb_header(minmax_16bit_signed_addrb_header)     ,

    .wea(minmax_16bit_signed_wea)                       ,
    .addra(minmax_16bit_signed_addra)                   ,
    .dina(minmax_16bit_signed_dina)                     ,
    .addrb(minmax_16bit_signed_addrb)                   ,// 读出数据地址
    .doutb(minmax_16bit_signed_doutb)                   ,// 读出数据
    
    .last(minmax_16bit_signed_last)       
    );

logic FIR_filter_clk                 ;
assign FIR_filter_clk = clk          ;
logic FIR_filter_rst_n               ;
assign FIR_filter_rst_n = rst_n      ;
logic FIR_filter_rst_n_crl           ;// pipeline
logic FIR_filter_en                  ;
logic [11:0]FIR_filter_len_of_coff   ;
logic [11:0]FIR_filter_len_of_num    ;

logic [11:0]FIR_filter_offset_num    ;

logic [2:0]FIR_filter_len_of_num_o  ;

logic [3:0]FIR_filter_reduce_width_in   ;
logic [3:0]FIR_filter_reduce_width_out  ;

logic FIR_filter_write_en           ;
logic FIR_filter_hold               ;

logic  [13:0]FIR_filter_addra_header[1:0];
logic [13:0]FIR_filter_addra[1:0]        ;

logic [13:0]FIR_filter_out_address_header;
logic [13:0]FIR_filter_out_address_o    ;

logic FIR_filter_fir                    ;
logic FIR_filter_mode                   ;

logic FIR_filter_last                   ;
logic FIR_filter_finish                 ;
assign PE_control_0_fir = FIR_filter_fir;
FIR_filter u_FIR_filter
(
    .clk(FIR_filter_clk)                 ,
    .rst_n(FIR_filter_rst_n)               ,
    .rst_n_crl(FIR_filter_rst_n_crl)           ,// pipeline
    .en(FIR_filter_en)                  ,
    .len_of_coff(FIR_filter_len_of_coff)   ,
    .len_of_num(FIR_filter_len_of_num)    ,
    
    .offset_num(FIR_filter_offset_num)    ,
    
    .len_of_num_o(FIR_filter_len_of_num_o)  ,
    
    .reduce_width_in(FIR_filter_reduce_width_in),
    .reduce_width_out(FIR_filter_reduce_width_out)  ,
    
    .write_en(FIR_filter_write_en)           ,
    .hold(FIR_filter_hold)               ,
    
    .addra_header(FIR_filter_addra_header) ,
    .addra(FIR_filter_addra)        ,
    
    .out_address_header(FIR_filter_out_address_header),
    .out_address_o(FIR_filter_out_address_o)    ,
    
    .fir(FIR_filter_fir)                    ,
    .mode(FIR_filter_mode)                  ,
    
    .last(FIR_filter_last)                  ,
    .finish(FIR_filter_finish)
    );

logic relu_clk                 ;
assign relu_clk = clk           ;
logic relu_rst_n               ;
assign relu_rst_n = rst_n       ;
logic relu_rst_n_crl           ;// pipeline
logic relu_en                  ;

logic [10:0]relu_len           ;
logic [13:0]relu_addra_header  ;
logic [13:0]relu_addrb_header  ;

logic relu_wea                ;
logic [13:0]relu_addra        ;
logic signed[15:0]relu_dina   ;
logic [13:0]relu_addrb        ;
logic signed[15:0]relu_doutb  ;

logic relu_last  ;

logic Find_peak_clk            ;
assign Find_peak_clk = clk     ;
logic Find_peak_rst_n          ;
assign Find_peak_rst_n = rst_n ;
logic Find_peak_rst_n_crl       ;// pipeline
logic Find_peak_en             ;

logic [11:0]Find_peak_len      ;

logic [13:0]Find_peak_addra_header   ;
logic [13:0]Find_peak_addrb_header   ;

logic Find_peak_wea                ;
logic [13:0]Find_peak_addra        ;
logic signed[15:0]Find_peak_dina   ;
logic [13:0]Find_peak_addrb        ;
logic signed[15:0]Find_peak_doutb  ;

logic [11:0]Find_peak_peak_len     ; 

logic Find_peak_last   ;

logic self_check_clk                ;
assign self_check_clk = clk         ;
logic self_check_rst_n              ;
assign self_check_rst_n = rst_n     ;
logic self_check_rst_n_crl          ;// pipeline
logic self_check_en                 ;

logic [7:0] self_check_index_1_last ;
logic [7:0] self_check_index_2_last ;
logic [7:0] self_check_index_3_last ;

logic self_check_last              ;
logic self_check_accept      ;

logic sigmoid_clk                 ;
assign sigmoid_clk = clk            ;
logic sigmoid_rst_n               ;
assign sigmoid_rst_n = rst_n        ;
logic sigmoid_rst_n_crl           ;// pipeline
logic sigmoid_en                  ;

logic [10:0]sigmoid_len           ;

logic [13:0]sigmoid_addra_header  ;
logic [13:0]sigmoid_addrb_header  ;

logic sigmoid_wea                ;
logic [13:0]sigmoid_addra        ;
logic signed[15:0]sigmoid_dina   ;
logic [13:0]sigmoid_addrb        ;
logic signed[15:0]sigmoid_doutb  ;

logic sigmoid_last                 ;

logic Peak_choice_clk                 ;
assign Peak_choice_clk = clk        ;
logic Peak_choice_rst_n               ;
assign Peak_choice_rst_n = rst_n    ;
logic Peak_choice_rst_n_crl           ;// pipeline
logic Peak_choice_en                  ;

logic [13:0]Peak_choice_addrb_header ;
logic [13:0]Peak_choice_addrb       ;
logic signed[15:0]Peak_choice_doutb ;

logic [11:0]Peak_choice_peak_len    ; 

//logic [7:0] Peak_choice_index_1_last ;
//logic [7:0] Peak_choice_index_2_last ;
//logic [7:0] Peak_choice_index_3_last ;

logic Peak_choice_last;

logic max_pooling_clk                 ;
assign max_pooling_clk = clk            ;
logic max_pooling_rst_n               ;
assign max_pooling_rst_n = rst_n        ;
logic max_pooling_rst_n_crl           ;// pipeline
logic max_pooling_en                  ;

logic [13:0]max_pooling_addra_header   ;
logic [13:0]max_pooling_addrb_header   ;
logic [10:0]max_pooling_len            ;

logic max_pooling_wea                 ;
logic [13:0]max_pooling_addra         ;
logic signed[15:0]max_pooling_dina    ;
logic [13:0]max_pooling_addrb         ;
logic signed[15:0]max_pooling_doutb   ;

logic max_pooling_last     ;

logic upsample_clk                 ;
assign upsample_clk = clk       ;
logic upsample_rst_n               ;
assign upsample_rst_n = rst_n   ;
logic upsample_rst_n_crl           ;// pipeline
logic upsample_en                  ;

logic [11:0]upsample_len           ;

logic [13:0]upsample_addra_header  ;
logic [13:0]upsample_addrb_header  ;

logic upsample_wea                ;
logic [13:0]upsample_addra        ;
logic signed[15:0]upsample_dina   ;
logic [13:0]upsample_addrb        ;
logic signed[15:0]upsample_doutb  ;

logic upsample_last           ;

logic conv_clk                 ;
assign conv_clk = clk;
logic conv_rst_n               ;
assign conv_rst_n = rst_n       ;
logic conv_rst_n_crl           ;// pipeline
logic conv_en                  ;

logic conv_wea ;

logic [11:0]conv_len_of_coff   ;
logic [11:0]conv_len_of_num    ;
logic [5:0] conv_in_ch_num     ;
logic [5:0] conv_out_ch_num    ;
logic [2:0]conv_len_of_num_o  ;
logic [7:0] conv_offset_num    ;// 其实就是数据长度128 64 32

logic [3:0]conv_reduce_width_in;
logic [3:0]conv_reduce_width_out  ;

logic conv_write_en           ;
logic conv_hold               ;

logic  [13:0]conv_addra_header[1:0];
logic [13:0]conv_addra[1:0]        ;

logic [13:0]conv_out_address_header;
logic [13:0]conv_out_address_o    ;

logic conv_mode                   ;

logic conv_last;

logic conv_finish    ;

logic conv_1d_clk                   ;
assign conv_1d_clk = clk            ;
logic conv_1d_rst_n                 ;
assign conv_1d_rst_n = rst_n        ;
logic conv_1d_rst_n_crl             ;// pipeline
logic conv_1d_en                    ;

logic conv_1d_wea                   ;

logic [11:0]conv_1d_len_of_coff     ;
logic [11:0]conv_1d_len_of_num      ;
logic [5:0] conv_1d_in_ch_num       ;
logic [5:0] conv_1d_out_ch_num      ;
logic [2:0]conv_1d_len_of_num_o     ;
logic [7:0] conv_1d_offset_num      ;// 其实就是数据长度128 64 32

logic [3:0]conv_1d_reduce_width_in  ;
logic [3:0]conv_1d_reduce_width_out ;

logic conv_1d_write_en           ;
logic conv_1d_hold               ;

logic [13:0]conv_1d_addra_header[1:0]   ;
logic [13:0]conv_1d_addra[1:0]          ;

logic [13:0]conv_1d_out_address_header  ;
logic [13:0]conv_1d_out_address_o       ;

logic conv_1d_mode                      ;

logic conv_1d_last                      ;
logic conv_1d_finish                    ;

logic void_conv_clk                ;
assign void_conv_clk = clk          ;
logic void_conv_rst_n              ;
assign void_conv_rst_n = rst_n      ;
logic void_conv_rst_n_crl          ;// pipeline
logic void_conv_en                 ;

logic void_conv_wea                 ;

logic [11:0]void_conv_len_of_coff   ;
logic [11:0]void_conv_len_of_num    ;
logic [5:0] void_conv_in_ch_num     ;
logic [5:0] void_conv_out_ch_num    ;
logic [2:0]void_conv_len_of_num_o   ;
logic [7:0] void_conv_offset_num    ;// 其实就是数据长度128 64 32

logic [3:0]void_conv_reduce_width_in;
logic [3:0]void_conv_reduce_width_out  ;

logic void_conv_write_en           ;
logic void_conv_hold               ;

logic  [13:0]void_conv_addra_header[1:0] ;
logic [13:0]void_conv_addra[1:0]        ;

logic [13:0]void_conv_out_address_header;
logic [13:0]void_conv_out_address_o    ;

logic void_conv_mode                   ;

logic void_conv_last                    ;
logic void_conv_finish                  ;


logic Find_Local_maximum_clk                 ;
assign Find_Local_maximum_clk = clk         ;
logic Find_Local_maximum_rst_n               ;
assign Find_Local_maximum_rst_n = rst_n     ;
logic Find_Local_maximum_rst_n_crl           ;// pipeline
logic Find_Local_maximum_en                  ;

logic [11:0]Find_Local_maximum_len           ;

logic [13:0]Find_Local_maximum_addra_header   ;
logic [13:0]Find_Local_maximum_addrb_header   ;

logic Find_Local_maximum_wea                ;
logic [13:0]Find_Local_maximum_addra        ;
logic signed[15:0]Find_Local_maximum_dina   ;
logic [13:0]Find_Local_maximum_addrb        ;
logic signed[15:0]Find_Local_maximum_doutb   ;

logic [11:0]Find_Local_maximum_peak_len      ; 

logic Find_Local_maximum_last ;
 
//logic output_io_clk                 ;
//assign output_io_clk = clk;
//logic output_io_rst_n               ;
//assign output_io_rst_n = rst_n      ;
//logic output_io_rst_n_crl           ;// pipeline
//logic output_io_en                  ;

//logic [7:0] output_io_index_1_last ;
//logic [7:0] output_io_index_2_last ;
//logic [7:0] output_io_index_3_last ;
//assign output_io_index_1_last = Peak_choice_index_1_last;
//assign output_io_index_2_last = Peak_choice_index_2_last;
//assign output_io_index_3_last = Peak_choice_index_3_last;
//logic [7:0] output_io_inde_last ;
//logic output_io_last ;
 
ABR u_ABR(
    .relu_clk(relu_clk)                     ,
    .relu_rst_n(relu_rst_n)                 ,
    .relu_rst_n_crl(relu_rst_n_crl)         ,// pipeline
    .relu_en(relu_en)                       ,
    
    .relu_len(relu_len)                     ,
    .relu_addra_header(relu_addra_header)   ,
    .relu_addrb_header(relu_addrb_header)   ,
    
    .relu_wea(relu_wea)                     ,
    .relu_addra(relu_addra)                 ,
    .relu_dina(relu_dina)                   ,
    .relu_addrb(relu_addrb)                 ,
    .relu_doutb(relu_doutb)                 ,
    
    .relu_last(relu_last)                   ,
    
    .Find_peak_clk(Find_peak_clk)           ,
    .Find_peak_rst_n(Find_peak_rst_n)       ,
    .Find_peak_rst_n_crl(Find_peak_rst_n_crl)   ,// pipeline
    .Find_peak_en(Find_peak_en)                 ,
    
    .Find_peak_len(Find_peak_len)           ,
    
    
    .Find_peak_addra_header(Find_peak_addra_header) ,
    .Find_peak_addrb_header(Find_peak_addrb_header) ,
    
    .Find_peak_wea(Find_peak_wea)                   ,
    .Find_peak_addra(Find_peak_addra)               ,
    .Find_peak_dina(Find_peak_dina)                 ,
    .Find_peak_addrb(Find_peak_addrb)               ,
    .Find_peak_doutb(Find_peak_doutb)               ,
    
    .Find_peak_peak_len(Find_peak_peak_len)         , 
    
    .Find_peak_last(Find_peak_last)                 ,
    
    .self_check_clk(self_check_clk)                 ,
    .self_check_rst_n(self_check_rst_n)             ,
    .self_check_rst_n_crl(self_check_rst_n_crl)     ,// pipeline
    .self_check_en(self_check_en)                   ,
    
    .self_check_index_1_last(self_check_index_1_last) ,
    .self_check_index_2_last(self_check_index_2_last) ,
    .self_check_index_3_last(self_check_index_3_last) ,
    
    .self_check_last(self_check_last)               ,
    .self_check_accept(self_check_accept)           ,
    
    .sigmoid_clk(sigmoid_clk)                       ,
    .sigmoid_rst_n(sigmoid_rst_n)                   ,
    .sigmoid_rst_n_crl(sigmoid_rst_n_crl)           ,// pipeline
    .sigmoid_en(sigmoid_en)                         ,
    
    .sigmoid_len(sigmoid_len)                       ,

    .sigmoid_addra_header(sigmoid_addra_header)     ,
    .sigmoid_addrb_header(sigmoid_addrb_header)     ,
    
    .sigmoid_wea(sigmoid_wea)                       ,
    .sigmoid_addra(sigmoid_addra)                   ,
    .sigmoid_dina(sigmoid_dina)                     ,
    .sigmoid_addrb(sigmoid_addrb)                   ,
    .sigmoid_doutb(sigmoid_doutb)                   ,
    
    .sigmoid_last(sigmoid_last)                     ,
    
    .Peak_choice_clk(Peak_choice_clk)               ,
    .Peak_choice_rst_n(Peak_choice_rst_n)           ,
    .Peak_choice_rst_n_crl(Peak_choice_rst_n_crl)   ,// pipeline
    .Peak_choice_en(Peak_choice_en)                 ,
    .Peak_choice_addrb_header(Peak_choice_addrb_header) ,
    .Peak_choice_addrb(Peak_choice_addrb)           ,
    .Peak_choice_doutb(Peak_choice_doutb)           ,
    
    .Peak_choice_peak_len(Peak_choice_peak_len)     , 
    
    .Peak_choice_index_1_last(Peak_choice_index_1_last) ,
    .Peak_choice_index_2_last(Peak_choice_index_2_last) ,
    .Peak_choice_index_3_last(Peak_choice_index_3_last) ,
    
    .Peak_choice_last(Peak_choice_last)             ,
    
    .max_pooling_clk(max_pooling_clk)               ,
    .max_pooling_rst_n(max_pooling_rst_n)           ,
    .max_pooling_rst_n_crl(max_pooling_rst_n_crl)   ,// pipeline
    .max_pooling_en(max_pooling_en)                 ,
    
    .max_pooling_addra_header(max_pooling_addra_header)   ,
    .max_pooling_addrb_header(max_pooling_addrb_header)   ,
    .max_pooling_len(max_pooling_len)               ,
    
    .max_pooling_wea(max_pooling_wea)               ,
    .max_pooling_addra(max_pooling_addra)           ,
    .max_pooling_dina(max_pooling_dina)             ,
    .max_pooling_addrb(max_pooling_addrb)           ,
    .max_pooling_doutb(max_pooling_doutb)           ,
    
    .max_pooling_last(max_pooling_last)             ,
    
    .upsample_clk(upsample_clk)                     ,
    .upsample_rst_n(upsample_rst_n)                 ,
    .upsample_rst_n_crl(upsample_rst_n_crl)         ,// pipeline
    .upsample_en(upsample_en)                       ,
    
    .upsample_len(upsample_len)                     ,
    
    .upsample_addra_header(upsample_addra_header)   ,
    .upsample_addrb_header(upsample_addrb_header)   ,
    
    .upsample_wea(upsample_wea)                     ,
    .upsample_addra(upsample_addra)                 ,
    .upsample_dina(upsample_dina)                   ,
    .upsample_addrb(upsample_addrb)                 ,
    .upsample_doutb(upsample_doutb)                 ,
    
    .upsample_last(upsample_last)                   ,
    
    .conv_clk(conv_clk)                             ,
    .conv_rst_n(conv_rst_n)                         ,
    .conv_rst_n_crl(conv_rst_n_crl)                 ,// pipeline
    .conv_en(conv_en)                               ,
    
    .conv_wea(conv_wea)                             ,
    
    .conv_len_of_coff(conv_len_of_coff)             ,
    .conv_len_of_num(conv_len_of_num)               ,
    .conv_in_ch_num(conv_in_ch_num)                 ,
    .conv_out_ch_num(conv_out_ch_num)               ,
    .conv_len_of_num_o(conv_len_of_num_o)           ,
    .conv_offset_num(conv_offset_num)               ,// 其实就是数据长度128 64 32
    
    .conv_reduce_width_in(conv_reduce_width_in)     ,
    .conv_reduce_width_out(conv_reduce_width_out)   ,
    
    .conv_write_en(conv_write_en)                   ,
    .conv_hold(conv_hold)                           ,
    
    .conv_addra_header(conv_addra_header)           ,
    .conv_addra(conv_addra)                         ,
    
    .conv_out_address_header(conv_out_address_header)   ,
    .conv_out_address_o(conv_out_address_o)         ,
    
    .conv_mode(conv_mode)                           ,
    
    .conv_last(conv_last)                           ,
    .conv_finish(conv_finish)                       ,

    .conv_1d_clk(conv_1d_clk)                       ,
    .conv_1d_rst_n(conv_1d_rst_n)                   ,
    .conv_1d_rst_n_crl(conv_1d_rst_n_crl)           ,// pipeline
    .conv_1d_en(conv_1d_en)                         ,
    
    .conv_1d_wea(conv_1d_wea)                       ,
    
    .conv_1d_len_of_coff(conv_1d_len_of_coff)       ,
    .conv_1d_len_of_num(conv_1d_len_of_num)         ,
    .conv_1d_in_ch_num(conv_1d_in_ch_num)           ,
    .conv_1d_out_ch_num(conv_1d_out_ch_num)         ,
    .conv_1d_len_of_num_o(conv_1d_len_of_num_o)     ,
    .conv_1d_offset_num(conv_1d_offset_num)         ,// 其实就是数据长度128 64 32
    
    .conv_1d_reduce_width_in(conv_1d_reduce_width_in)   ,
    .conv_1d_reduce_width_out(conv_1d_reduce_width_out) ,
    
    .conv_1d_write_en(conv_1d_write_en)             ,
    .conv_1d_hold(conv_1d_hold)                     ,
    
    .conv_1d_addra_header(conv_1d_addra_header)     ,
    .conv_1d_addra(conv_1d_addra)                   ,
    
    .conv_1d_out_address_header(conv_1d_out_address_header) ,
    .conv_1d_out_address_o(conv_1d_out_address_o)           ,
    
    .conv_1d_mode(conv_1d_mode)                     ,
    
    .conv_1d_last(conv_1d_last)                     ,
    .conv_1d_finish(conv_1d_finish)                 ,
    
    .void_conv_clk(void_conv_clk)                   ,
    .void_conv_rst_n(void_conv_rst_n)               ,
    .void_conv_rst_n_crl(void_conv_rst_n_crl)       ,// pipeline
    .void_conv_en(void_conv_en)                     ,
    
    .void_conv_wea(void_conv_wea)                   ,
    
    .void_conv_len_of_coff(void_conv_len_of_coff)   ,
    .void_conv_len_of_num(void_conv_len_of_num)     ,
    .void_conv_in_ch_num(void_conv_in_ch_num)       ,
    .void_conv_out_ch_num(void_conv_out_ch_num)     ,
    .void_conv_len_of_num_o(void_conv_len_of_num_o) ,
    .void_conv_offset_num(void_conv_offset_num)     ,// 其实就是数据长度128 64 32
    
    .void_conv_reduce_width_in(void_conv_reduce_width_in)   ,
    .void_conv_reduce_width_out(void_conv_reduce_width_out) ,
    
    .void_conv_write_en(void_conv_write_en)                 ,
    .void_conv_hold(void_conv_hold)                         ,
    
    .void_conv_addra_header(void_conv_addra_header)         ,
    .void_conv_addra(void_conv_addra)                       ,
    
    .void_conv_out_address_header(void_conv_out_address_header) ,
    .void_conv_out_address_o(void_conv_out_address_o)           ,
    
    .void_conv_mode(void_conv_mode)                         ,
    
    .void_conv_last(void_conv_last)                         ,
    .void_conv_finish(void_conv_finish),
    
    .Find_Local_maximum_clk(Find_Local_maximum_clk)                 ,
    .Find_Local_maximum_rst_n(Find_Local_maximum_rst_n)             ,
    .Find_Local_maximum_rst_n_crl(Find_Local_maximum_rst_n_crl)     ,// pipeline
    .Find_Local_maximum_en(Find_Local_maximum_en)                   ,
    
    .Find_Local_maximum_len(Find_Local_maximum_len)                 ,

    .Find_Local_maximum_addra_header(Find_Local_maximum_addra_header)   ,
    .Find_Local_maximum_addrb_header(Find_Local_maximum_addrb_header)   ,
    
    .Find_Local_maximum_wea(Find_Local_maximum_wea)                 ,
    .Find_Local_maximum_addra(Find_Local_maximum_addra)             ,
    .Find_Local_maximum_dina(Find_Local_maximum_dina)               ,
    .Find_Local_maximum_addrb(Find_Local_maximum_addrb)             ,
    .Find_Local_maximum_doutb(Find_Local_maximum_doutb)             ,
    
    .Find_Local_maximum_peak_len(Find_Local_maximum_peak_len)       , 
    .Find_Local_maximum_last(Find_Local_maximum_last)               ,
    
//    .output_io_clk(output_io_clk)                 ,
//    .output_io_rst_n(output_io_rst_n)               ,
//    .output_io_rst_n_crl(output_io_rst_n_crl)           ,// pipeline
//    .output_io_en(output_io_en)                  ,

//    .output_io_index_1_last(output_io_index_1_last) ,
//    .output_io_index_2_last(output_io_index_2_last) ,
//    .output_io_index_3_last(output_io_index_3_last) ,
    
//    .output_io_inde_last(output_io_inde_last) ,
//    .output_io_last(output_io_last)    ,
    .debug(debug)
    );
    
logic DFT_clk                 ;
assign DFT_clk = clk          ;
logic DFT_rst_n               ;
assign DFT_rst_n = rst_n      ;
logic DFT_rst_n_crl           ;// pipeline
logic DFT_en                  ;

logic [11:0]DFT_len_of_num    ;

logic [2:0]DFT_len_of_num_o  ;

logic DFT_write_en           ;
logic DFT_hold               ;

logic [13:0]DFT_addra_header[1:0] ;
logic [13:0]DFT_addra[1:0]        ;

logic DFT_mode                    ;

logic DFT_last                    ;

logic signed [31:0]DFT_dft_Real   ;
logic signed [31:0]DFT_dft_Imaginary;
assign DFT_dft_Real = PE_control_0_dft_Real;
assign DFT_dft_Imaginary = PE_control_0_dft_Imaginary;
//logic [64:0]DFT_last_dft            ;
//logic [64:0]DFT_last_dft_1          ;
//logic [64:0]DFT_last_dft_2          ;
logic DFT_finish                    ;

ASSR u_ASSR(
    .DFT_clk(DFT_clk)                       ,
    .DFT_rst_n(DFT_rst_n)                   ,
    .DFT_rst_n_crl(DFT_rst_n_crl)           ,// pipeline
    .DFT_en(DFT_en)                         ,
    
    .DFT_len_of_num(DFT_len_of_num)         ,

    .DFT_len_of_num_o(DFT_len_of_num_o)     ,
    
    .DFT_write_en(DFT_write_en)             ,
    .DFT_hold(DFT_hold)                     ,
    
    .DFT_addra_header(DFT_addra_header)     ,
    .DFT_addra(DFT_addra)                   ,

    .DFT_mode(DFT_mode)                     ,
    
    .DFT_last(DFT_last)                     ,
    
    .DFT_dft_Real(DFT_dft_Real)             ,
    .DFT_dft_Imaginary(DFT_dft_Imaginary)   ,
    .DFT_last_dft(DFT_last_dft)             ,
    
    .DFT_finish(DFT_finish)
    );


// corr
logic corr_clk                 ;
assign corr_clk = clk          ;
logic corr_rst_n               ;
assign corr_rst_n = rst_n      ;
logic corr_rst_n_crl           ;// pipeline
logic corr_en                  ;
logic [11:0]corr_len_of_coff   ;
logic [11:0]corr_len_of_num    ;

logic [2:0]corr_len_of_num_o  ;

logic corr_wea                 ;
logic signed [31:0]corr_corr_data ;
logic signed[9:0] corr_max_index  ;
logic signed[9:0] corr_max_index_final;
logic corr_write_en           ;
logic corr_hold               ;

logic [13:0]corr_addra_header[1:0] ;
logic [13:0]corr_addra[1:0]       ;

logic corr_mode                 ;

logic corr_last                 ;
logic corr_finish               ;

AERP u_AERP(
    // corr
    .corr_clk(corr_clk)                 ,
    .corr_rst_n(corr_rst_n)             ,
    .corr_rst_n_crl(corr_rst_n_crl)     ,// pipeline
    .corr_en(corr_en)                  ,
    .corr_len_of_coff(corr_len_of_coff) ,
    .corr_len_of_num(corr_len_of_num)   ,
    
    .corr_len_of_num_o(corr_len_of_num_o) ,
    
    .corr_wea(corr_wea)               ,
    .corr_corr_data(corr_corr_data)  ,
    .corr_max_index(corr_max_index)  ,
    .corr_max_index_final(corr_max_index_final),
    
    .corr_write_en(corr_write_en)       ,
    .corr_hold(corr_hold)               ,
    
    .corr_addra_header(corr_addra_header) ,
    .corr_addra(corr_addra)       ,
    
    .corr_mode(corr_mode)                 ,
    
    .corr_last(corr_last)                 ,
    .corr_finish(corr_finish)             
    );   

// average
logic [4:0]average_state_mode_2 ;
logic [4:0]average_state_mode_3 ;
logic [2:0]corr_cnt             ;
logic average_finish_3          ;// AERP
logic average_finish_ASSR       ;// ASSR

// fir
logic [3:0]FIR_filter_state_mode_1      ;
logic [4:0]FIR_filter_state_mode_2      ;
logic [4:0]FIR_filter_state_mode_2_cnt  ;
logic FIR_filter_finish_3               ;// AERP

// AERP
logic [4:0] PE_control_0_state_mode_2;

logic [4:0] corr_state_mode_2   ;
logic [4:0] corr_state_mode_2_cnt   ;

//logic [4:0]corr_average_time;
logic corr_average_en       ;

// ASSR
logic [4:0]dft_state        ;
//logic [4:0]db_level_ASSR    ;
logic ASSR_en               ;
//logic [64:0]next_last_dft   ;
logic [1:0] dft_assr_num;
//logic ASSR_FINISH           ;

logic [3:0]FIR_filter_state_mode_3;
logic FIR_filter_finish_pre;
//logic FIR_filter_finish_cnt;
//logic FIR_filter_finish_match;

// ABR
logic [6:0]ABR_state;
//logic ABR_FINISH    ;

always_comb begin
    if(mode == 'd3)begin
        rom_array_clk[3] = clk  ;
        rom_array_clk[6] = clk  ;
    end
    else begin
        rom_array_clk[3] = 0  ;
        rom_array_clk[6] = 0  ;
    end
end

always_comb begin
    if(mode == 'd4)begin
        rom_array_clk[4] = clk  ;
    end
    else begin
        rom_array_clk[4] = clk  ;
    end
end

always_comb begin
    if(mode == 'd5)begin
        rom_array_clk[5] = clk  ;
        rom_array_clk[10] = clk ;
    end
    else begin
        rom_array_clk[5] = clk  ;
        rom_array_clk[10] = clk ;
    end
end

always_comb begin
    if(mode == 'd3 || mode == 'd4)begin
        rom_array_clk[7] = clk  ;
    end
    else begin
        rom_array_clk[7] = 0  ;
    end
end

always_comb begin
    if(mode == 'd3 || mode == 'd4 || mode == 'd5)begin
        rom_array_clk[8] = clk  ;
    end
    else begin
        rom_array_clk[8] = 0  ;
    end
end

always_comb begin
    if(mode == 'd4 || mode == 'd5)begin
        rom_array_clk[9] = clk  ;
    end
    else begin
        rom_array_clk[9] = 0  ;
    end
end

always_comb begin
    if(!rst_n)begin
        rom_array_addrb[3] = 'd0;
    end
    else begin
        if(mode == 'd3 && fir_en && (!FIR_filter_finish_pre))begin
            rom_array_addrb[3] = PE_control_0_addrb_rom_ram_array_weight;
        end
        else begin
            rom_array_addrb[3] = 'd0;
        end
    end
end

always_comb begin
    if(!rst_n)begin
        rom_array_addrb[4] = 'd0;
    end
    else begin
        if(mode == 'd4 && fir_en && (!FIR_filter_finish_pre))begin
            rom_array_addrb[4] = PE_control_0_addrb_rom_ram_array_weight;
        end
        else begin
            rom_array_addrb[4] = 'd0;
        end
    end
end

always_comb begin
    if(!rst_n)begin
        rom_array_addrb[5] = 'd0    ;
    end
    else begin
        if(mode == 'd5 && fir_en && (!FIR_filter_finish_pre))begin
            rom_array_addrb[5] = PE_control_0_addrb_rom_ram_array_weight;
        end
        else begin
            rom_array_addrb[5] = 'd0;
        end
    end
end


always_comb begin
    if(!rst_n)begin
        rom_array_addrb[6] = 'd0   ;
    end
    else begin
        if(mode == 'd3 && FIR_filter_finish_pre && (dft_assr_num == 'd1))begin
            rom_array_addrb[6] = PE_control_0_addrb_rom_ram_array_weight;
        end
        else begin
            rom_array_addrb[6] = 'd0;
        end
    end
end

always_comb begin
    if(!rst_n)begin
        rom_array_addrb[7] = 'd0;
    end
    else begin
        if(mode == 'd3 && FIR_filter_finish_pre && (dft_assr_num == 'd2))begin
            rom_array_addrb[7] = PE_control_0_addrb_rom_ram_array_weight;
        end
        else if(mode == 'd4 && FIR_filter_finish_pre && (dft_assr_num == 'd1))begin
            rom_array_addrb[7] = PE_control_0_addrb_rom_ram_array_weight;
        end        
        else begin
            rom_array_addrb[7] = 'd0;
        end
    end
end

always_comb begin
    if(!rst_n)begin
        rom_array_addrb[8] = 'd0;
    end
    else begin
        if(mode == 'd3 && FIR_filter_finish_pre && (dft_assr_num == 'd3))begin
            rom_array_addrb[8] = PE_control_0_addrb_rom_ram_array_weight;
        end
        else if(mode == 'd4 && FIR_filter_finish_pre && (dft_assr_num == 'd2))begin
            rom_array_addrb[8] = PE_control_0_addrb_rom_ram_array_weight;
        end
        else if(mode == 'd5 && FIR_filter_finish_pre && (dft_assr_num == 'd1))begin
            rom_array_addrb[8] = PE_control_0_addrb_rom_ram_array_weight;
        end
        else begin
            rom_array_addrb[8] = 'd0;
        end
    end
end

always_comb begin
    if(!rst_n)begin
        rom_array_addrb[9] = 'd0;
    end
    else begin
        if(mode == 'd4 && FIR_filter_finish_pre && (dft_assr_num == 'd3))begin
            rom_array_addrb[9] = PE_control_0_addrb_rom_ram_array_weight;
        end
        else if(mode == 'd5 && FIR_filter_finish_pre && (dft_assr_num == 'd2))begin
            rom_array_addrb[9] = PE_control_0_addrb_rom_ram_array_weight;
        end        
        else begin
            rom_array_addrb[9] = 'd0;
        end
    end
end

always_comb begin
    if(!rst_n)begin
        rom_array_addrb[10] = 'd0;
    end
    else begin
        if(mode == 'd5 && FIR_filter_finish_pre && (dft_assr_num == 'd3))begin
            rom_array_addrb[10] = PE_control_0_addrb_rom_ram_array_weight;
        end
        else begin
            rom_array_addrb[10] = 'd0;
        end
    end
end


always_comb begin
    if(mode == 'd1)begin
        if(ABR_state == 'd6 || ABR_state == 'd9 || ABR_state == 'd12 
        || ABR_state == 'd14 || ABR_state == 'd17 || ABR_state == 'd18 
        || ABR_state == 'd21 || ABR_state == 'd22 || ABR_state == 'd24)begin
            rom_array_addrb[0] = PE_control_0_addrb_rom_ram_array_weight ;
        end           
        else begin
            rom_array_addrb[0] = 'd0;
        end
    end
    else begin
        rom_array_addrb[0] = 'd0;
    end
end


always_comb begin
    if(mode == 'd1)begin
        rom_array_clk[0] = clk  ;
        rom_array_clk[2] = clk  ;
    end
    else begin
        rom_array_clk[0] = 0    ;
        rom_array_clk[2] = 0    ;
    end
end


always_comb begin
    if(mode == 'd1 || mode == 'd2)begin
        rom_array_clk[1] = clk  ;
        rom_array_addrb[1] = PE_control_0_addrb_rom_ram_array_weight;
    end
    else begin
        rom_array_clk[1] = 0    ;
        rom_array_addrb[1] = 'd0;
    end
end


always_comb begin
    if(mode == 'd1)begin
        rom_array_clk[2] = clk  ;
        if((ABR_state == 'd1) && (!fir_en))begin
            rom_array_addrb[2] = PE_control_0_addrb_rom_ram_array_weight;
        end
        else if((ABR_state == 'd2) && fir_en)begin
            rom_array_addrb[2] = PE_control_0_addrb_rom_ram_array_weight;
        end
        else begin
            rom_array_addrb[2] = 'd0;
        end
    end
    else begin
        rom_array_clk[2] = 0    ;
        rom_array_addrb[2] = 'd0;
    end
end

always_comb begin
    if(!rst_n)begin
        average_ram_wea = 0      ;
        average_ram_addra = 'd0  ;
        average_ram_dina = 'd0   ;
    end
    else begin
        if((mode == 'd2) && (corr_cnt == 'd0))begin
            average_ram_wea = average_wea      ;
            average_ram_addra = average_addra  ;
            average_ram_dina = average_dina    ;
        end
        else if(mode == 'd1)begin
            if(ABR_state == 'd0)begin
                average_ram_wea = average_wea      ;
                average_ram_addra = average_addra  ;
                average_ram_dina = average_dina    ;
            end
            else if(ABR_state == 'd5 && (!self_check_accept))begin
                average_ram_wea = minmax_16bit_signed_wea      ;
                average_ram_addra = minmax_16bit_signed_addra  ;
                average_ram_dina = minmax_16bit_signed_dina    ;
            end
            else begin
                average_ram_wea = 0      ;
                average_ram_addra = 'd0  ;
                average_ram_dina = 'd0   ;
            end
        end
        else if((mode == 'd3) || (mode == 'd4) || (mode == 'd5))begin
            if(average_finish_ASSR)begin
                average_ram_wea = 0      ;
                average_ram_addra = 'd0  ;
                average_ram_dina = 'd0   ;
            end
            else begin
                average_ram_wea = average_wea      ;
                average_ram_addra = average_addra  ;
                average_ram_dina = average_dina    ;                 
            end
        end        
        else begin
            average_ram_wea = 0      ;
            average_ram_addra = 'd0  ;
            average_ram_dina = 'd0   ;
        end
    end
end


always_comb begin
    if(!rst_n)begin
        average_ram_1_wea = 0      ;
        average_ram_1_addra = 'd0  ;
        average_ram_1_dina = 'd0   ;
    end
    else begin
        if((mode == 'd2) && (corr_cnt == 'd1))begin
            average_ram_1_wea = average_wea      ;
            average_ram_1_addra = average_addra  ;
            average_ram_1_dina = average_dina    ;            
        end
        else begin
            average_ram_1_wea = 0      ;
            average_ram_1_addra = 'd0  ;
            average_ram_1_dina = 'd0   ;
        end
    end
end

always_comb begin
    if(!rst_n)begin
        average_ram_2_wea = 0      ;
        average_ram_2_addra = 'd0  ;
        average_ram_2_dina = 'd0   ;
    end
    else begin
        if((mode == 'd2) && (corr_cnt == 'd2))begin
            average_ram_2_wea = average_wea      ;
            average_ram_2_addra = average_addra  ;
            average_ram_2_dina = average_dina    ;
        end
        else begin
            average_ram_2_wea = 0      ;
            average_ram_2_addra = 'd0  ;
            average_ram_2_dina = 'd0   ;
        end
    end
end


always_comb begin
    if(!rst_n)begin
        average_ram_addrb = 'd0; 
    end
    else if(mode == 'd2)begin
        if(average_finish_3)begin
            average_ram_addrb = PE_control_0_addrb_rom_ram_array_data   ;
        end
        else begin
            if(corr_cnt == 'd0)begin
                average_ram_addrb = average_addrb   ;
            end 
            else begin
                average_ram_addrb = 'd0 ;
            end
        end
    end
    else if(mode == 'd3 || mode == 'd4 || mode == 'd5)begin
        if(FIR_filter_state_mode_3 == 'd1 || FIR_filter_state_mode_3 == 'd2 || dft_state == 'd1)begin
            average_ram_addrb = PE_control_0_addrb_rom_ram_array_data   ;
        end
        else begin
            average_ram_addrb = average_addrb   ;
        end
    end
    else if(mode == 'd1)begin
        if(ABR_state == 'd0)begin
            average_ram_addrb = average_addrb;
        end
        else if(ABR_state == 'd1)begin
            average_ram_addrb = PE_control_0_addrb_rom_ram_array_data;
        end
        else if((ABR_state == 'd5) && (!self_check_accept))begin
            average_ram_addrb = minmax_16bit_signed_addrb;
        end
        else if(ABR_state == 'd6 || ABR_state == 'd9 || ABR_state == 'd12 
        || ABR_state == 'd14 || ABR_state == 'd17 || ABR_state == 'd18 
        || ABR_state == 'd21 || ABR_state == 'd22 || ABR_state == 'd24)begin
            average_ram_addrb = PE_control_0_addrb_rom_ram_array_data;
        end        
        else begin
            average_ram_addrb = 'd0 ;
        end
    end
    else begin
        average_ram_addrb = 'd0     ;
    end
end

always_comb begin
    if(!rst_n)begin
        average_ram_1_addrb = 'd0; 
    end
    else begin
        if(average_finish_3)begin
            if((!fir_en) && (corr_state_mode_2_cnt == 'd0))begin
                average_ram_1_addrb = PE_control_0_addrb_rom_ram_array_weight;
            end
            else if((!fir_en) && (corr_state_mode_2_cnt == 'd2))begin
                average_ram_1_addrb = PE_control_0_addrb_rom_ram_array_data;
            end
            else if(fir_en)begin
                average_ram_1_addrb = PE_control_0_addrb_rom_ram_array_data;
            end
            else begin
                average_ram_1_addrb = 'd0   ;
            end
        end
        else begin
            if(corr_cnt == 'd1)begin
                average_ram_1_addrb = average_addrb;
            end 
            else begin
                average_ram_1_addrb = 0;
            end            
        end
    end
end

always_comb begin
    if(!rst_n)begin
        average_ram_2_addrb = 'd0; 
    end
    else begin
        if(average_finish_3)begin
            if((!fir_en) && (corr_state_mode_2_cnt == 'd2 || corr_state_mode_2_cnt == 'd1))begin
                average_ram_2_addrb = PE_control_0_addrb_rom_ram_array_weight;
            end
            else if(fir_en)begin
                average_ram_2_addrb = PE_control_0_addrb_rom_ram_array_data;
            end            
            else begin
                average_ram_2_addrb = 'd0   ;
            end
        end
        else begin
            if(corr_cnt == 'd2)begin
                average_ram_2_addrb = average_addrb;
            end 
            else begin
                average_ram_2_addrb = 0;
            end            
        end
    end
end


always_comb begin
    if(!rst_n)begin
        fir_ram_0_wea = 0       ;
        fir_ram_0_addra = 'd0   ;
        fir_ram_0_dina =  'd0   ;
    end
    else begin
        if(mode == 'd2)begin
            if(fir_en && (FIR_filter_state_mode_2_cnt == 'd0))begin
                fir_ram_0_wea = PE_control_0_wea                    ;
                fir_ram_0_addra = PE_control_0_addra_rom_ram_array  ;
                fir_ram_0_dina = PE_control_0_dina_rom_ram_array    ;
            end
            else begin
                fir_ram_0_wea = 0       ;
                fir_ram_0_addra = 'd0   ;
                fir_ram_0_dina =  'd0   ;
            end
        end
        else if(mode == 'd3 || mode == 'd4 || mode == 'd5)begin
            if(average_finish_ASSR && (!FIR_filter_finish_pre) && fir_en)begin
                fir_ram_0_wea = PE_control_0_wea                    ;
                fir_ram_0_addra = PE_control_0_addra_rom_ram_array  ;
                fir_ram_0_dina = PE_control_0_dina_rom_ram_array    ;
            end
            else begin
                fir_ram_0_wea = 0       ;
                fir_ram_0_addra = 'd0   ;
                fir_ram_0_dina =  'd0   ;
            end
        end
        else if(mode == 'd1)begin
            if(ABR_state == 'd1)begin
                fir_ram_0_wea = PE_control_0_wea                    ;
                fir_ram_0_addra = PE_control_0_addra_rom_ram_array  ;
                fir_ram_0_dina = PE_control_0_dina_rom_ram_array    ;
            end
            else begin
                fir_ram_0_wea = 0       ;
                fir_ram_0_addra = 'd0   ;
                fir_ram_0_dina =  'd0   ;
            end
        end
        else begin
            fir_ram_0_wea = 0       ;
            fir_ram_0_addra = 'd0   ;
            fir_ram_0_dina =  'd0   ;        
        end
    end
end

always_comb begin
    if(!rst_n)begin
        fir_ram_1_wea = 0       ;
        fir_ram_1_addra = 'd0   ;
        fir_ram_1_dina =  'd0   ;
    end
    else begin
        if(mode == 'd2)begin
            if(fir_en)begin
                if(FIR_filter_state_mode_2_cnt == 'd1)begin
                    fir_ram_1_wea = PE_control_0_wea                    ;
                    fir_ram_1_addra = PE_control_0_addra_rom_ram_array  ;
                    fir_ram_1_dina = PE_control_0_dina_rom_ram_array    ;        
                end
                else begin
                    fir_ram_1_wea = 0       ;
                    fir_ram_1_addra = 'd0   ;
                    fir_ram_1_dina =  'd0   ;        
                end  
            end
            else begin
                fir_ram_1_wea = 0       ;
                fir_ram_1_addra = 'd0   ;
                fir_ram_1_dina =  'd0   ;
            end
        end
        else if(mode == 'd1)begin
            if(ABR_state == 'd2)begin
                fir_ram_1_wea = PE_control_0_wea                    ;
                fir_ram_1_addra = PE_control_0_addra_rom_ram_array  ;
                fir_ram_1_dina = PE_control_0_dina_rom_ram_array    ;            
            end
            else begin
                fir_ram_1_wea = 0       ;
                fir_ram_1_addra = 'd0   ;
                fir_ram_1_dina =  'd0   ;            
            end
        end       
        else begin
            fir_ram_1_wea = 0       ;
            fir_ram_1_addra = 'd0   ;
            fir_ram_1_dina =  'd0   ;              
        end
    end
end

always_comb begin
    if(!rst_n)begin
        fir_ram_2_wea = 0       ;
        fir_ram_2_addra = 'd0   ;
        fir_ram_2_dina =  'd0   ;
    end
    else begin
        if(mode == 'd2)begin
            if(fir_en)begin
                if(FIR_filter_state_mode_2_cnt == 'd2)begin
                    fir_ram_2_wea = PE_control_0_wea                    ;
                    fir_ram_2_addra = PE_control_0_addra_rom_ram_array  ;
                    fir_ram_2_dina = PE_control_0_dina_rom_ram_array    ;        
                end
                else begin
                    fir_ram_2_wea = 0       ;
                    fir_ram_2_addra = 'd0   ;
                    fir_ram_2_dina =  'd0   ;        
                end  
            end
        end    
        else begin
            fir_ram_2_wea = 0       ;
            fir_ram_2_addra = 'd0   ;
            fir_ram_2_dina =  'd0   ;                 
        end
    end
end


always_comb begin
    if(mode == 'd2)begin
        if(fir_en)begin
            if(corr_state_mode_2_cnt == 'd0 || corr_state_mode_2_cnt == 'd1)begin
                fir_ram_0_addrb = PE_control_0_addrb_rom_ram_array_data[8:0] ;
            end
            else begin
                fir_ram_0_addrb = 'd0   ;
            end
        end
        else begin
            fir_ram_0_addrb = 'd0   ;
        end
    end
    else if(mode == 'd3 || mode == 'd4 || mode == 'd5)begin
        if(FIR_filter_finish_pre && fir_en)begin
            fir_ram_0_addrb = PE_control_0_addrb_rom_ram_array_data[8:0] ;
        end
        else begin
            fir_ram_0_addrb = 'd0;
        end
    end
    else if(mode == 'd1)begin
        if(ABR_state == 'd2)begin
            fir_ram_0_addrb = PE_control_0_addrb_rom_ram_array_data[8:0] ;
        end
        else if((ABR_state == 'd3) && (!fir_en))begin
            fir_ram_0_addrb = Find_Local_maximum_addrb[8:0];
        end
        else begin
            fir_ram_0_addrb = 'd0   ;
        end
    end
    else begin
        fir_ram_0_addrb = 'd0   ;
    end        
end


always_comb begin
    if(!rst_n)begin
        fir_ram_1_addrb = 'd0   ;
    end
    else begin
        if(mode == 'd2)begin
            if(fir_en)begin
                if(corr_state_mode_2_cnt == 'd0)begin
                    fir_ram_1_addrb = PE_control_0_addrb_rom_ram_array_weight;
                end
                else begin
                    if(corr_state_mode_2_cnt == 'd2)begin
                        fir_ram_1_addrb = PE_control_0_addrb_rom_ram_array_data; 
                    end
                    else begin
                        fir_ram_1_addrb = 'd0   ; 
                    end
                end
            end
        end
        else if(mode == 'd1)begin
            if(ABR_state == 'd3 && fir_en)begin
                fir_ram_1_addrb = Find_Local_maximum_addrb ;
            end
            else begin
                fir_ram_1_addrb = 'd0   ;
            end
        end     
        else begin
            fir_ram_1_addrb = 'd0   ;
        end
    end
end

always_comb begin
    if(!rst_n)begin
        fir_ram_2_addrb = 'd0   ; 
    end
    else begin
        if(fir_en)begin
            if(corr_state_mode_2_cnt == 'd1 || corr_state_mode_2_cnt == 'd2)begin
                fir_ram_2_addrb = PE_control_0_addrb_rom_ram_array_weight;
            end
            else begin
                fir_ram_2_addrb = 'd0; 
            end
        end
        else begin
            fir_ram_2_addrb = 'd0   ; 
        end
    end
end

always_comb begin
    if(!rst_n)begin
        activation_ram_addrb = 'd0  ;
    end
    else if(mode == 'd1)begin
        if(ABR_state == 'd4 || ABR_state == 'd27)begin
            activation_ram_addrb = Peak_choice_addrb        ;
        end
        else if(ABR_state == 'd9 || ABR_state == 'd12 
        || ABR_state == 'd14 || ABR_state == 'd17 || ABR_state == 'd18 
        || ABR_state == 'd21 || ABR_state == 'd22 || ABR_state == 'd24)begin
            activation_ram_addrb = PE_control_0_addrb_rom_ram_array_data ;
        end
        else if(ABR_state == 'd7 || ABR_state == 'd10 || ABR_state == 'd13 || ABR_state == 'd15 || ABR_state == 'd19 || ABR_state == 'd23)begin
            activation_ram_addrb = relu_addrb ;
        end        
        else if(ABR_state == 'd8 || ABR_state == 'd11)begin
            activation_ram_addrb = max_pooling_addrb;
        end         
        else if(ABR_state == 'd16 || ABR_state == 'd20)begin
            activation_ram_addrb = upsample_addrb   ;
        end
        else if(ABR_state == 'd25)begin
            activation_ram_addrb = sigmoid_addrb   ;
        end   
        else if(ABR_state == 'd26)begin
            activation_ram_addrb = Find_peak_addrb   ;
        end             
        else begin
            activation_ram_addrb = 'd0;
        end
    end
    else begin
        activation_ram_addrb = 'd0;
    end
end

always_comb begin
    if(!rst_n)begin
        activation_ram_wea = 0      ;
        activation_ram_addra = 'd0  ;
        activation_ram_dina = 'd0   ;
    end
    else if(mode == 'd1)begin
        if(ABR_state == 'd3)begin
            activation_ram_wea = Find_Local_maximum_wea     ;
            activation_ram_addra = Find_Local_maximum_addra ;
            activation_ram_dina = Find_Local_maximum_dina   ;
        end
        else if(ABR_state == 'd6 || ABR_state == 'd9 || ABR_state == 'd12 || ABR_state == 'd14 || 
                ABR_state == 'd17 || ABR_state == 'd18 || ABR_state == 'd21 || ABR_state == 'd22
                 || ABR_state == 'd24)begin
            activation_ram_wea = PE_control_0_wea                   ;
            activation_ram_addra = PE_control_0_addra_rom_ram_array ;
            activation_ram_dina = PE_control_0_dina_rom_ram_array   ;
        end
        else if(ABR_state == 'd7 || ABR_state == 'd10 || ABR_state == 'd13 || ABR_state == 'd15 || 
                ABR_state == 'd19 || ABR_state == 'd23)begin
            activation_ram_wea = relu_wea       ;
            activation_ram_addra = relu_addra   ;
            activation_ram_dina = relu_dina     ;
        end
        else if(ABR_state == 'd8 || ABR_state == 'd11)begin
            activation_ram_wea = max_pooling_wea       ;
            activation_ram_addra = max_pooling_addra   ;
            activation_ram_dina = max_pooling_dina     ;
        end
        else if(ABR_state == 'd16 || ABR_state == 'd20)begin
            activation_ram_wea = upsample_wea       ;
            activation_ram_addra = upsample_addra   ;
            activation_ram_dina = upsample_dina     ;
        end     
        else if(ABR_state == 'd25)begin
            activation_ram_wea = sigmoid_wea       ;
            activation_ram_addra = sigmoid_addra   ;
            activation_ram_dina = sigmoid_dina     ;
        end           
        else if(ABR_state == 'd26)begin
            activation_ram_wea = Find_peak_wea       ;
            activation_ram_addra = Find_peak_addra   ;
            activation_ram_dina = Find_peak_dina     ;
        end           
        else begin
            activation_ram_wea = 0      ;
            activation_ram_addra = 'd0  ;
            activation_ram_dina = 'd0   ;
        end
    end
    else begin
        activation_ram_wea = 0      ;
        activation_ram_addra = 'd0  ;
        activation_ram_dina = 'd0   ;
    end
end

always_comb begin
    if(mode == 'd1)begin
        activation_ram_clka = clk;
        activation_ram_clkb = clk;
    end
    else begin
        activation_ram_clka = 0 ;
        activation_ram_clkb = 0 ;
    end
end

always_comb begin
    if(!rst_n)begin
        average_doutb = 'd0                 ;
    end
    else if(corr_cnt == 'd0)begin
        average_doutb = average_ram_doutb   ;
    end
    else if(corr_cnt == 'd1)begin
        average_doutb = average_ram_1_doutb  ;
    end
    else if(corr_cnt == 'd2)begin
        average_doutb = average_ram_2_doutb  ;
    end  
    else begin
        average_doutb = 'd0;
    end      
end

always_comb begin
    if(!rst_n)begin
        PE_control_0_en = 0                 ;
        PE_control_0_mode = 'd0             ;
        PE_control_0_hold = 0               ; 
        PE_control_0_Head_address[0] = 'd0 ;
        PE_control_0_Head_address[1] = 'd0 ;
        PE_control_0_len = 'd0             ;
        PE_control_0_out_address = 'd0     ;
        PE_control_0_reduce_width = 'd0    ;
    end
    else begin
        if(mode == 'd2 && average_finish_3)begin
            if(fir_en)begin
               if(!FIR_filter_finish_3)begin 
                    PE_control_0_en = FIR_filter_write_en;
                    PE_control_0_mode = FIR_filter_mode;
                    PE_control_0_hold = FIR_filter_hold;
                    PE_control_0_Head_address[0] = FIR_filter_addra[0]  ;
                    PE_control_0_Head_address[1] = FIR_filter_addra[1]  ;
                    PE_control_0_len = FIR_filter_len_of_num_o                 ;
                    PE_control_0_out_address = FIR_filter_out_address_o        ;
                    PE_control_0_reduce_width = FIR_filter_reduce_width_out    ; 
                end
                else begin
                    PE_control_0_en = corr_write_en ;
                    PE_control_0_mode = corr_mode   ;
                    PE_control_0_hold = corr_hold   ;
                    PE_control_0_Head_address[0] = corr_addra[0]    ;
                    PE_control_0_Head_address[1] = corr_addra[1]    ;
                    PE_control_0_len = corr_len_of_num_o            ;
                    PE_control_0_out_address <= 'd0                 ;
                    PE_control_0_reduce_width <= 'd0                ;                   
                end             
            end
            else begin
                PE_control_0_en = corr_write_en ;
                PE_control_0_mode = corr_mode   ;
                PE_control_0_hold = corr_hold   ;
                PE_control_0_Head_address[0] = corr_addra[0]    ;
                PE_control_0_Head_address[1] = corr_addra[1]    ;
                PE_control_0_len = corr_len_of_num_o            ;
                PE_control_0_out_address = 'd0                 ;
                PE_control_0_reduce_width = 'd0                ;
            end
        end
        else if(mode == 'd3 || mode == 'd4 || mode == 'd5)begin
            if(!FIR_filter_finish_pre)begin
                PE_control_0_en = FIR_filter_write_en;
                PE_control_0_mode = FIR_filter_mode;
                PE_control_0_hold = FIR_filter_hold;
                PE_control_0_Head_address[0] = FIR_filter_addra[0]  ;
                PE_control_0_Head_address[1] = FIR_filter_addra[1]  ;
                PE_control_0_len = FIR_filter_len_of_num_o                 ;
                PE_control_0_out_address = FIR_filter_out_address_o        ;
                PE_control_0_reduce_width = FIR_filter_reduce_width_out    ; 
            end
            else if(FIR_filter_finish_pre)begin
                PE_control_0_en = DFT_write_en   ;
                PE_control_0_mode = DFT_mode     ;
                PE_control_0_hold = DFT_hold     ;
                PE_control_0_Head_address[0] = DFT_addra[0]  ;
                PE_control_0_Head_address[1] = DFT_addra[1]  ;
                PE_control_0_len = DFT_len_of_num_o          ;
                PE_control_0_out_address = 'd0     ;
                PE_control_0_reduce_width = 'd0    ; 
            end
            else begin
                PE_control_0_en = 0;
                PE_control_0_mode = 'd0        ;
                PE_control_0_hold = 0          ; 
                PE_control_0_Head_address[0] = 'd0 ;
                PE_control_0_Head_address[1] = 'd0 ;
                PE_control_0_len = 'd0             ;
                PE_control_0_out_address = 'd0     ;
                PE_control_0_reduce_width = 'd0    ;
            end            
        end
        else if(mode == 'd1)begin
            if(((ABR_state == 'd1) || (ABR_state == 'd2)))begin
                PE_control_0_en = FIR_filter_write_en   ;
                PE_control_0_mode = FIR_filter_mode     ;
                PE_control_0_hold = FIR_filter_hold     ;
                PE_control_0_Head_address[0] = FIR_filter_addra[0]  ;
                PE_control_0_Head_address[1] = FIR_filter_addra[1]  ;
                PE_control_0_len = FIR_filter_len_of_num_o                 ;
                PE_control_0_out_address = FIR_filter_out_address_o        ;
                PE_control_0_reduce_width = FIR_filter_reduce_width_out    ;
            end        
            else if((ABR_state == 'd6) || (ABR_state == 'd9) || (ABR_state == 'd12))begin
                PE_control_0_en = conv_write_en   ;
                PE_control_0_mode = conv_mode     ;
                PE_control_0_hold = conv_hold     ;
                PE_control_0_Head_address[0] = conv_addra[0]  ;
                PE_control_0_Head_address[1] = conv_addra[1]  ;
                PE_control_0_len = conv_len_of_num_o                 ;
                PE_control_0_out_address = conv_out_address_o        ;
                PE_control_0_reduce_width = conv_reduce_width_out    ;
            end
            else if((ABR_state == 'd14) || (ABR_state == 'd18) || (ABR_state == 'd22) || (ABR_state == 'd24))begin
                PE_control_0_en = void_conv_write_en   ;
                PE_control_0_mode = void_conv_mode     ;
                PE_control_0_hold = void_conv_hold     ;
                PE_control_0_Head_address[0] = void_conv_addra[0]  ;
                PE_control_0_Head_address[1] = void_conv_addra[1]  ;
                PE_control_0_len = void_conv_len_of_num_o                 ;
                PE_control_0_out_address = void_conv_out_address_o        ;
                PE_control_0_reduce_width = void_conv_reduce_width_out    ;            
            end
            else if((ABR_state == 'd17) || (ABR_state == 'd21))begin
                PE_control_0_en = conv_1d_write_en   ;
                PE_control_0_mode = conv_1d_mode     ;
                PE_control_0_hold = conv_1d_hold     ;
                PE_control_0_Head_address[0] = conv_1d_addra[0]  ;
                PE_control_0_Head_address[1] = conv_1d_addra[1]  ;
                PE_control_0_len = conv_1d_len_of_num_o                 ;
                PE_control_0_out_address = conv_1d_out_address_o        ;
                PE_control_0_reduce_width = conv_1d_reduce_width_out    ;               
            end
            else begin
                PE_control_0_en = 0                 ;
                PE_control_0_mode = 'd0             ;
                PE_control_0_hold = 0               ;
                PE_control_0_Head_address[0] = 'd0  ;
                PE_control_0_Head_address[1] = 'd0  ;
                PE_control_0_len = 'd0              ;
                PE_control_0_out_address = 'd0      ;
                PE_control_0_reduce_width = 'd0     ;
            end 
        end
        else begin
            PE_control_0_en = 0                 ;
            PE_control_0_mode = 'd0             ;
            PE_control_0_hold = 0               ; 
            PE_control_0_Head_address[0] = 'd0  ;
            PE_control_0_Head_address[1] = 'd0  ;
            PE_control_0_len = 'd0              ;
            PE_control_0_out_address = 'd0      ;
            PE_control_0_reduce_width = 'd0     ;
        end
    end
end

always_comb begin
    if(!rst_n)begin
        PE_control_0_doutb_rom_ram_array_data = 'd0 ;
    end
    else begin
        if(mode == 'd2 && average_finish_3)begin
            if(fir_en)begin
                if(!FIR_filter_finish_3)begin
                    if(FIR_filter_state_mode_2_cnt == 'd0)begin
                        PE_control_0_doutb_rom_ram_array_data = average_ram_doutb   ;
                    end
                    else if(FIR_filter_state_mode_2_cnt == 'd1)begin
                        PE_control_0_doutb_rom_ram_array_data = average_ram_1_doutb ;
                    end
                    else if(FIR_filter_state_mode_2_cnt == 'd2)begin
                        PE_control_0_doutb_rom_ram_array_data = average_ram_2_doutb ;
                    end               
                    else begin
                        PE_control_0_doutb_rom_ram_array_data = 'd0     ;
                    end 
                end
                else begin
                    if(corr_state_mode_2_cnt == 'd0)begin
                        PE_control_0_doutb_rom_ram_array_data = fir_ram_0_doutb;
                    end
                    else if(corr_state_mode_2_cnt == 'd1)begin
                        PE_control_0_doutb_rom_ram_array_data = fir_ram_0_doutb;
                    end
                    else if(corr_state_mode_2_cnt == 'd2)begin
                        PE_control_0_doutb_rom_ram_array_data = fir_ram_1_doutb;
                    end               
                    else begin
                        PE_control_0_doutb_rom_ram_array_data = 'd0     ;
                    end                    
                end
            end
            else begin
                if(corr_state_mode_2_cnt == 'd0)begin
                    PE_control_0_doutb_rom_ram_array_data = average_ram_doutb;
                end
                else if(corr_state_mode_2_cnt == 'd1)begin
                    PE_control_0_doutb_rom_ram_array_data = average_ram_doutb;
                end
                else if(corr_state_mode_2_cnt == 'd2)begin
                    PE_control_0_doutb_rom_ram_array_data = average_ram_1_doutb;
                end               
                else begin
                    PE_control_0_doutb_rom_ram_array_data = 'd0     ;
                end                
            end
        end
        else if(mode == 'd3 || mode == 'd4 || mode == 'd5)begin
            if((!fir_en) && FIR_filter_finish_pre)begin
                PE_control_0_doutb_rom_ram_array_data = average_ram_doutb   ;
            end
            else if(fir_en && FIR_filter_finish_pre)begin
                PE_control_0_doutb_rom_ram_array_data = fir_ram_0_doutb   ;
            end                  
            else if(fir_en && (!FIR_filter_finish_pre) && average_finish_ASSR)begin
                PE_control_0_doutb_rom_ram_array_data = average_ram_doutb   ;
            end
            else begin
                PE_control_0_doutb_rom_ram_array_data = 'd0   ;
            end
        end        
        else if(mode == 'd1)begin
            if(ABR_state == 'd1)begin
                PE_control_0_doutb_rom_ram_array_data = average_ram_doutb   ;
            end
            else if(ABR_state == 'd2)begin
                PE_control_0_doutb_rom_ram_array_data = fir_ram_0_doutb   ;
            end
            else if(ABR_state == 'd3)begin
                if(fir_en)begin
                    PE_control_0_doutb_rom_ram_array_data = average_ram_doutb   ;
                end
                else begin
                    PE_control_0_doutb_rom_ram_array_data = fir_ram_0_doutb   ;
                end
            end
            else if(ABR_state == 'd6)begin
                PE_control_0_doutb_rom_ram_array_data = average_ram_doutb   ;
            end          
            else if(ABR_state == 'd9 || ABR_state == 'd12 || ABR_state == 'd14 || 
                    ABR_state == 'd17 || ABR_state == 'd18 || ABR_state == 'd21 || ABR_state == 'd22 || 
                    ABR_state == 'd24)begin
                PE_control_0_doutb_rom_ram_array_data = activation_ram_doutb   ;
            end              
            else begin
                PE_control_0_doutb_rom_ram_array_data = 'd0 ;
            end
        end
        else begin
            PE_control_0_doutb_rom_ram_array_data = 'd0 ;
        end
    end
end


always_comb begin
    if(!rst_n)begin
        PE_control_0_doutb_rom_ram_array_weight = 'd0   ;
    end
    else begin
        if(mode == 'd2 && average_finish_3)begin
            if(fir_en)begin
                if(!FIR_filter_finish_3)begin
                    if(FIR_filter_state_mode_2_cnt == 'd0)begin
                        PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[1];
                    end
                    else if(FIR_filter_state_mode_2_cnt == 'd1)begin
                        PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[1];                    
                    end
                    else if(FIR_filter_state_mode_2_cnt == 'd2)begin
                        PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[1];                    
                    end               
                    else begin
                        PE_control_0_doutb_rom_ram_array_weight = 'd0   ;                
                    end 
                end
                else begin
                    if(corr_state_mode_2_cnt == 'd0)begin
                        PE_control_0_doutb_rom_ram_array_weight = fir_ram_1_doutb;
                    end
                    else if(corr_state_mode_2_cnt == 'd1)begin
                        PE_control_0_doutb_rom_ram_array_weight = fir_ram_2_doutb;                    
                    end
                    else if(corr_state_mode_2_cnt == 'd2)begin
                        PE_control_0_doutb_rom_ram_array_weight = fir_ram_2_doutb;                    
                    end               
                    else begin
                        PE_control_0_doutb_rom_ram_array_weight = 'd0   ;
                    end                    
                end
            end
            else begin
                if(corr_state_mode_2_cnt == 'd0)begin
                    PE_control_0_doutb_rom_ram_array_weight = average_ram_1_doutb;
                end
                else if(corr_state_mode_2_cnt == 'd1)begin
                    PE_control_0_doutb_rom_ram_array_weight = average_ram_2_doutb;                    
                end
                else if(corr_state_mode_2_cnt == 'd2)begin
                    PE_control_0_doutb_rom_ram_array_weight = average_ram_2_doutb;                    
                end               
                else begin
                    PE_control_0_doutb_rom_ram_array_weight = 'd0   ;                
                end                
            end
        end
        else if(mode == 'd3)begin
            if(fir_en && (!FIR_filter_finish_pre))begin
                PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[3];
            end        
            else if(FIR_filter_finish_pre && (dft_assr_num == 'd1))begin
                PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[6];
            end
            else if(FIR_filter_finish_pre && (dft_assr_num == 'd2))begin
                PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[7];
            end            
            else if(FIR_filter_finish_pre && (dft_assr_num == 'd3))begin
                PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[8];
            end            
            else begin
                PE_control_0_doutb_rom_ram_array_weight = 'd0   ;
            end
        end
        else if(mode == 'd4)begin
            if(fir_en && (!FIR_filter_finish_pre))begin
                PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[4];
            end
            else if(FIR_filter_finish_pre && (dft_assr_num == 'd1))begin
                PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[7];
            end
            else if(FIR_filter_finish_pre && (dft_assr_num == 'd2))begin
                PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[8];
            end            
            else if(FIR_filter_finish_pre && (dft_assr_num == 'd3))begin
                PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[9];
            end            
            else begin
                PE_control_0_doutb_rom_ram_array_weight = 'd0   ;
            end
        end      
         else if(mode == 'd5)begin
            if(fir_en && (!FIR_filter_finish_pre))begin
                PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[5];
            end
            else if(FIR_filter_finish_pre && (dft_assr_num == 'd1))begin
                PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[8];
            end
            else if(FIR_filter_finish_pre && (dft_assr_num == 'd2))begin
                PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[9];
            end            
            else if(FIR_filter_finish_pre && (dft_assr_num == 'd3))begin
                PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[10];
            end            
            else begin
                PE_control_0_doutb_rom_ram_array_weight = 'd0   ;
            end
        end                
        else if(mode == 'd1)begin
            if(ABR_state == 'd1)begin
                if(fir_en)begin
                    PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[1]   ;
                end
                else begin
                    PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[2]   ;
                end
            end
            else if(ABR_state == 'd2)begin
                PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[2]   ;
            end
            else if(ABR_state == 'd6 || ABR_state == 'd9 || ABR_state == 'd12 || ABR_state == 'd14 || 
                    ABR_state == 'd17 || ABR_state == 'd18 || ABR_state == 'd21 || ABR_state == 'd22 || 
                    ABR_state == 'd24)begin
                PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[0]   ;
            end                
            else begin
                PE_control_0_doutb_rom_ram_array_weight = 'd0 ;
            end
        end        
        else begin
            PE_control_0_doutb_rom_ram_array_weight = 'd0   ;            
        end
    end
end


logic [7:0]average_state_mode_1     ;

always_ff @(posedge clk)begin
    if(!rst_n)begin
        average_en <= 'd0           ;
        average_rst_n_crl <= 'd1    ;
        average_average_time <= 'd0 ;
        average_len <= 'd0          ;
        average_addra_header <= 'd0 ;
        average_addrb_header <= 'd0 ;
        average_Sum_up <= 0         ;
        average_num_1 <= 'd1;
        // 
        corr_cnt <= 'd0             ;
        average_state_mode_2 <= 'd0 ;
        average_finish_3 <= 0       ;
        // 
        average_state_mode_3 <= 'd0 ;
        average_finish_ASSR <= 0    ;
        
        average_state_mode_1 <= 'd0 ;
    end
    else begin
        if(mode == 'd2)begin
            case(average_state_mode_2)
                'd0:begin
                    average_rst_n_crl <= 'd1    ;
                    if(en || corr_average_en)begin
                        average_state_mode_2 <= 'd1 ;
                        average_en <= 'd1           ;
                        average_average_time <= average_average_time_AERP_1;
                        average_len <= 'd128        ;
                        if(corr_average_en)begin
                            if(corr_average_time > 'd0)begin
                                average_Sum_up <= 1 ;
                                average_num_1 <= average_average_time_AERP_1 + (corr_average_time - 'd1) * average_average_time_AERP_2;
                                average_average_time <= average_average_time_AERP_2;
                            end
                            else begin
                                average_average_time <= average_average_time_AERP_1;
                                average_Sum_up <= 0 ;
                                average_num_1 <= 'd1;
                            end
                        end
                        else begin
                            average_average_time <= average_average_time_AERP_1;
                            average_Sum_up <= 0     ;
                            average_num_1 <= 'd1    ;
                        end
                        average_finish_3 <= 0       ;
                    end          
                end
                
                'd1:begin
                    if(average_finish && (corr_cnt == 'd2))begin
                        average_en <= 'd0           ;
                        average_rst_n_crl <= 'd0    ;
                        average_state_mode_2 <= 'd0 ;
                        average_finish_3 <= 1       ;
                        corr_cnt <= 'd0             ;
                        average_Sum_up <= 0         ;
                        average_num_1 <= 'd1        ;
                    end
                    else if(average_finish && (corr_cnt == 'd0))begin
                        corr_cnt <= corr_cnt + 'd1  ;
                        average_en <= 'd0           ;
                        average_rst_n_crl <= 'd0    ;
                    end
                    else if(average_finish && (corr_cnt == 'd1))begin
                        corr_cnt <= corr_cnt + 'd1  ;
                        average_en <= 'd0           ;
                        average_rst_n_crl <= 'd0    ;
                    end                    
                    else begin
                        average_rst_n_crl <= 'd1    ;
                        average_en <= 'd1           ;
                    end
                end    
                'd2:begin
                    average_en <= 'd0           ;
                    average_rst_n_crl <= 'd1    ;
                    average_average_time <= 'd0 ;
                    average_len <= 'd0          ;
                    average_addra_header <= 'd0 ;
                    average_addrb_header <= 'd0 ;
                    average_Sum_up <= 0         ;
                    average_num_1 <= 'd1        ;
                    
                    corr_cnt <= 'd0             ;
                    average_state_mode_2 <= 'd0 ;
                end
            endcase
        end
        else if(mode == 'd3 || mode == 'd4 || mode == 'd5)begin
            case(average_state_mode_3)
                'd0:begin
                    average_rst_n_crl <= 'd1    ;
                    
                    if(en)begin
                        average_state_mode_3 <= 'd1 ;
                        average_en <= 'd1           ;
                        average_average_time <= average_average_time_ASSR;
                        average_len <= 'd488        ;
                    end          
                    else if(ASSR_en)begin
                        average_state_mode_3 <= 'd1 ;
                        average_en <= 'd1           ;
                        average_average_time <= average_average_time_ASSR;
                        average_len <= 'd488        ;                        
                    end
                    else if(FIR_filter_finish_pre)begin
                        average_finish_ASSR <= 0    ;
                    end
                end    
                
                'd1:begin
                    if(average_finish)begin
                        average_finish_ASSR <= 1    ;
                        average_en <= 'd0           ;
                        average_rst_n_crl <= 'd0    ;
                        average_state_mode_3 <= 'd0 ;
                    end
                end
                
                default:average_state_mode_3 <= 'd0 ;
                
            endcase        
        end
        else if(mode == 'd1)begin
            case(average_state_mode_1)
                'd0:begin
                    average_rst_n_crl <= 'd1    ;
                    if(en)begin
                        average_state_mode_1 <= 'd1 ;
                        average_en <= 'd1           ;
                        average_average_time <= average_average_time_ABR ;
                        average_len <= 'd128        ;
                    end
                end    
                
                'd1:begin
                    if(average_finish)begin
                        average_en <= 'd0           ;
                        average_rst_n_crl <= 'd0    ;
                        average_state_mode_1 <= 'd0 ;
                    end
                end
                
                default:average_state_mode_1 <= 'd0;
                
            endcase            
        end
    end
end    


always_ff @(posedge clk)begin
    if(!rst_n)begin
        PE_control_0_state_mode_2 <= 'd0;
        PE_control_0_rst_n_crl <= 0     ;
    end
    else begin
        if(mode == 'd2)begin
            case(PE_control_0_state_mode_2)
                
                'd0:begin
                    PE_control_0_rst_n_crl <= 1     ;
                    if(average_finish && (corr_cnt == 'd2) && fir_en)begin
                        PE_control_0_state_mode_2 <= 'd1    ;
                    end       
                    else if(average_finish && (corr_cnt == 'd2) && (!fir_en))begin
                        PE_control_0_state_mode_2 <= 'd2    ;
                    end                         
                end
                
                'd1:begin
                    if(FIR_filter_finish && ((FIR_filter_state_mode_2_cnt == 'd0) || (FIR_filter_state_mode_2_cnt == 'd1)))begin
                        PE_control_0_rst_n_crl <= 0     ;
                    end
                    else if(FIR_filter_finish && (FIR_filter_state_mode_2_cnt == 'd2))begin
                        PE_control_0_rst_n_crl <= 0     ;                        
                        PE_control_0_state_mode_2 <= 'd2;
                    end
//                    else if(FIR_filter_finish_3)begin
//                        PE_control_0_state_mode_2 <= 'd2;
//                    end
                    else begin
                        PE_control_0_rst_n_crl <= 1     ;
                    end
                end
                
                'd2:begin
                    if(corr_average_en)begin
                        PE_control_0_rst_n_crl <= 0     ;
                        PE_control_0_state_mode_2 <= 'd0;                        
                    end
                    else if(corr_state_mode_2_cnt == 'd0 && corr_finish)begin
                        PE_control_0_rst_n_crl <= 0     ; 
                    end
                    else if(corr_state_mode_2_cnt == 'd1 && corr_finish)begin 
                        PE_control_0_rst_n_crl <= 0     ;
                    end
                    else if(corr_state_mode_2_cnt == 'd2 && corr_finish)begin 
                        PE_control_0_rst_n_crl <= 0     ;
                        PE_control_0_state_mode_2 <= 'd0;
                    end                    
                    else begin
                        PE_control_0_rst_n_crl <= 1     ;
                    end
                end     
            endcase
        end
        else if(mode == 'd3 || mode == 'd4|| mode == 'd5)begin
            if(DFT_finish)begin
                PE_control_0_rst_n_crl <= 0 ;
            end
            else if(FIR_filter_finish)begin
                PE_control_0_rst_n_crl <= 0 ;
            end
            else begin
                PE_control_0_rst_n_crl <= 1 ;
            end
        end
        else if(mode == 'd1)begin
            if(FIR_filter_finish)begin
                PE_control_0_rst_n_crl <= 0 ;
            end
            else if(conv_1d_finish)begin
                PE_control_0_rst_n_crl <= 0 ;
            end
            else if(conv_finish)begin
                PE_control_0_rst_n_crl <= 0 ;
            end
            else if(void_conv_finish)begin
                PE_control_0_rst_n_crl <= 0 ;
            end            
            else begin
                PE_control_0_rst_n_crl <= 1 ;
            end            
        end
    end
end 


always_comb begin
    if(!rst_n)begin
        FIR_filter_last = 0;
    end
    else begin
        if((mode == 'd2) && fir_en && average_finish_3 && !FIR_filter_finish_3)begin
            FIR_filter_last = PE_control_0_last;
        end
        else if(mode == 'd3 || mode == 'd4 || mode == 'd5)begin
            if(FIR_filter_state_mode_3 == 'd1)begin
                FIR_filter_last = PE_control_0_last;
            end
            else begin
                FIR_filter_last = 0;
            end
        end
        else if(mode == 'd1)begin
            if(FIR_filter_state_mode_1 == 'd1 || FIR_filter_state_mode_1 == 'd2)begin
                FIR_filter_last = PE_control_0_last;
            end
            else begin
                FIR_filter_last = 0;
            end        
        end
        else begin
            FIR_filter_last = 0;
        end
    end
end


// 这个模块控制fir

always_ff @(posedge clk)begin
    if(!rst_n)begin
        FIR_filter_state_mode_2 <= 'd0      ;
        FIR_filter_state_mode_2_cnt <= 'd0  ;
        
        FIR_filter_state_mode_3 <= 'd0      ;
        
        FIR_filter_rst_n_crl <= 'd1         ;
        FIR_filter_en <= 'd0                ;
        FIR_filter_len_of_coff <= 'd0       ;
        FIR_filter_len_of_num <= 'd0        ;
        FIR_filter_offset_num <= 'd0        ;
        FIR_filter_reduce_width_in <= 'd0   ;
        FIR_filter_addra_header[0]<= 'd0    ;
        FIR_filter_addra_header[1]<= 'd0    ;
        FIR_filter_out_address_header <= 'd0;
        FIR_filter_finish_3 <= 0            ;
        
        FIR_filter_finish_pre <= 0;
        
        FIR_filter_state_mode_1 <= 'd0;
    end
    else begin
        if(mode == 'd2)begin
            case(FIR_filter_state_mode_2)
                'd0:begin
                    FIR_filter_rst_n_crl <= 'd1;
                    if(average_finish && (corr_cnt == 'd2) && fir_en)begin
                        FIR_filter_state_mode_2 <= 'd1      ;
                        FIR_filter_en <= 1                  ;
                        FIR_filter_len_of_coff <= 'd25      ;
                        FIR_filter_len_of_num <= 'd128      ;
                        FIR_filter_offset_num <= 'd13       ;
                        FIR_filter_reduce_width_in <= 'd3   ;
                        FIR_filter_state_mode_2_cnt <= 'd0  ;
                        
                        FIR_filter_finish_3 <= 0            ;
                    end
                    else if(average_finish && (corr_cnt == 'd2) && (!fir_en))begin
                        FIR_filter_finish_3 <= 1            ;
                    end                    
                    else if(corr_average_en)begin
                        FIR_filter_finish_3 <= 0            ;                   
                    end
                end
                
                'd1:begin
                    if(FIR_filter_finish && (FIR_filter_state_mode_2_cnt == 'd0 || FIR_filter_state_mode_2_cnt == 'd1))begin
                        FIR_filter_state_mode_2_cnt <= FIR_filter_state_mode_2_cnt + 'd1;
                        FIR_filter_rst_n_crl <= 0           ; 
                        FIR_filter_en <= 'd0                ;
                    end
                    else if(FIR_filter_finish && (FIR_filter_state_mode_2_cnt == 'd2))begin
                        FIR_filter_rst_n_crl <= 0           ; 
                    
                        FIR_filter_state_mode_2 <= 'd0      ;
                        FIR_filter_state_mode_2_cnt <= 'd3  ;
                        
                        FIR_filter_rst_n_crl <= 'd1         ;
                        FIR_filter_en <= 'd0                ;
                        FIR_filter_len_of_coff <= 'd0       ;
                        FIR_filter_len_of_num <= 'd0        ;
                        FIR_filter_offset_num <= 'd0        ;
                        FIR_filter_reduce_width_in <= 'd0   ;
                        FIR_filter_addra_header[0]<= 'd0    ;
                        FIR_filter_addra_header[1]<= 'd0    ;
                        FIR_filter_out_address_header <= 'd0;
                        
                        FIR_filter_finish_3 <= 1            ;
                    end
                    else begin
                        FIR_filter_rst_n_crl <= 1           ; 
                        FIR_filter_en <= 'd1                ;
                    end
                end          
            endcase
        end
        else if(mode == 'd3 || mode == 'd4 || mode == 'd5)begin
            case(FIR_filter_state_mode_3)
            'd0:begin
                FIR_filter_rst_n_crl <= 'd1     ;
                if(average_finish)begin
                    if(fir_en)begin
                        FIR_filter_state_mode_3 <= 'd1  ;
                        FIR_filter_en <= 'd1            ;
                        FIR_filter_len_of_num <= 'd488  ;
                        FIR_filter_len_of_coff <= 'd22  ;
                        FIR_filter_offset_num <= 'd11   ;
                        FIR_filter_reduce_width_in <= 'd3  ;
                        FIR_filter_addra_header[0]<= 'd0    ;
                        FIR_filter_addra_header[1]<= 'd0    ;
                        FIR_filter_out_address_header <= 'd0; 
                    end
                    else begin
                        FIR_filter_finish_pre <= 1  ;
                    end
                end
                else if(DFT_finish && (dft_assr_num == 'd3))begin
                    FIR_filter_finish_pre <= 0  ;
                end                               
            end
            
            'd1:begin
                if(FIR_filter_finish)begin
                    FIR_filter_rst_n_crl <= 'd0     ;
                    FIR_filter_state_mode_3 <= 'd0  ;
                    FIR_filter_en <= 'd0            ;
                    FIR_filter_finish_pre <= 1      ;
                end
                else begin
                    FIR_filter_rst_n_crl <= 'd1     ;
                end                
            end
            
            default:FIR_filter_state_mode_3 <= 'd0;
            
            endcase
        end
        else if(mode == 'd1)begin
            case(FIR_filter_state_mode_1)
            'd0:begin
                if(average_finish)begin
                    if(fir_en)begin
                        FIR_filter_en <= 1                  ;
                        FIR_filter_state_mode_1 <= 'd1      ;
                        FIR_filter_len_of_coff <= 'd25      ;
                        FIR_filter_len_of_num <= 'd128      ;
                        FIR_filter_offset_num <= 'd13       ;
                        FIR_filter_reduce_width_in <= 'd10  ;
                    end
                    else begin
                        FIR_filter_state_mode_1 <= 'd2      ;
                        FIR_filter_en <= 1                  ;
                        FIR_filter_len_of_coff <= 'd40      ;
                        FIR_filter_len_of_num <= 'd128      ;
                        FIR_filter_offset_num <= 'd20       ;
                        FIR_filter_reduce_width_in <= 'd9   ;
                    end
                end                
            end
            'd1:begin
                if(FIR_filter_finish)begin
                    FIR_filter_rst_n_crl <= 'd0     ;
                    FIR_filter_en <= 0              ;
                    FIR_filter_state_mode_1 <= 'd2  ;
                end
            end
            'd2:begin
                if(FIR_filter_finish)begin
                    FIR_filter_rst_n_crl <= 'd0     ;
                    FIR_filter_state_mode_1 <= 'd0  ;
                end 
                else begin
                    FIR_filter_rst_n_crl <= 'd1         ;
                    FIR_filter_en <= 1                  ;
                    FIR_filter_len_of_coff <= 'd40      ;
                    FIR_filter_len_of_num <= 'd128      ;
                    FIR_filter_offset_num <= 'd20       ;
                    FIR_filter_reduce_width_in <= 'd9   ;                    
                end               
            end

            default:FIR_filter_state_mode_1 <= 'd0      ;
            
            endcase
        end
    end
end   

always_comb begin
    if(!rst_n)begin
        corr_wea = 0    ;
        corr_last = 0   ;
    end
    else begin
        if(mode == 'd2 && FIR_filter_finish_3)begin
            corr_wea = PE_control_0_wea     ;
            corr_last = PE_control_0_last   ;
        end
        else begin
            corr_wea = 0    ;
            corr_last = 0   ;
        end
    end
end

// 这个always是AERP
assign corr_corr_data = PE_control_0_corr_data;
always_ff @(posedge clk)begin
    if(!rst_n)begin
        corr_rst_n_crl <= 1         ;
        corr_state_mode_2 <= 'd0    ;
        corr_en <= 0                ;
        corr_len_of_coff <= 'd0     ;
        corr_len_of_num <= 'd0      ;
        corr_addra_header[0] <= 'd0 ;
        corr_addra_header[1] <= 'd0 ;
        
        corr_average_time <= 'd0    ;
        corr_average_en <= 0        ;
        db_level <= 'd10            ;
        AERP_FINISH <= 0            ;
        
        corr_state_mode_2_cnt <= 'd0;
        PE_control_0_corr <= 0      ;
        
        AERP_first_finish <= 0      ;
        AERP_first_finish_next <= 0 ;
    end
    else begin
        if(mode == 'd2)begin
            case(corr_state_mode_2)
                'd0:begin
                    corr_average_en <= 0        ;
                    AERP_first_finish <= 0      ;
                    AERP_first_finish_next <= 0 ;
                    if((fir_en && FIR_filter_finish && (FIR_filter_state_mode_2_cnt == 'd2)) || 
                    ((!fir_en) && average_finish && (corr_cnt == 'd2)))begin
                        corr_state_mode_2 <= 'd1    ;
                        corr_en <= 1                ;
                        corr_len_of_coff <= 'd128   ;
                        corr_len_of_num <= 'd128    ;

                        corr_rst_n_crl <= 1     ;
                        PE_control_0_corr <= 1  ;
                    end          
                end
                
                'd1:begin
                    if(db_level > 'd1)begin
                        if(corr_average_time < corr_average_time_in)begin   // 这里的数字可以修改
                            if(corr_state_mode_2_cnt < 'd3)begin
                                if(corr_finish)begin
                                    corr_rst_n_crl <= 0         ;
                                    if(corr_max_index_final <= corr_max_index_final_in)begin  // 这里的数字可以修改
                                        corr_state_mode_2_cnt <= corr_state_mode_2_cnt + 'd1;
                                    end
                                    else begin
                                        corr_state_mode_2_cnt <= 'd0;
                                        corr_state_mode_2 <= 'd0    ;
                                        corr_average_en <= 1        ;
                                        corr_average_time <= corr_average_time + 'd1;
                                        PE_control_0_corr <= 0      ;
                                        
                                        // just for debug
                                        AERP_first_finish <= 1      ;
                                    end
                                end
                                else begin
                                    corr_rst_n_crl <= 1     ;
                                end
                            end
                            else begin
                                db_level <= db_level - 'd1  ;
                                corr_average_time <= 'd0    ;
                                corr_rst_n_crl <= 0         ;
                                corr_en <= 0                ;
                                corr_state_mode_2 <= 'd0    ;
                                
                                corr_average_en <= 1        ;
                                PE_control_0_corr <= 0      ;
                                corr_state_mode_2_cnt <= 'd0;
                                AERP_first_finish_next <= 1 ;
                            end
                        end
                        else begin
                            corr_rst_n_crl <= 0         ;
                            corr_state_mode_2 <= 'd0    ;
                            AERP_FINISH <= 1            ;
                        end
                    end
                    else begin
                        corr_rst_n_crl <= 0         ;
                        corr_state_mode_2 <= 'd0    ;
                        AERP_FINISH <= 1            ;                        
                    end
                end     
                
                default:  corr_state_mode_2 <= 'd0 ;
                
            endcase
        end
    end
end 

always_comb begin
    if(dft_state == 'd1)begin
        DFT_last = PE_control_0_last;
    end
    else begin
        DFT_last = 0    ;
    end
end

// 这个always是ASSR
always_ff @(posedge clk)begin
    if(!rst_n)begin
        DFT_rst_n_crl <= 1          ;
        DFT_en <= 0                 ;
        dft_state <= 'd0            ;
        DFT_len_of_num <= 'd0       ;
        DFT_addra_header[0] <= 'd0  ;
        DFT_addra_header[1] <= 'd0  ;
        
        db_level_ASSR <= 'd10        ;
        ASSR_en <= 0                ;
        dft_assr_num <= 'd0         ;
        ASSR_FINISH <= 0            ;
        PE_control_0_dft <= 0       ;
        
        ASSR_first_finish <= 0      ;
        DFT_last_dft_1 <= 'd0       ;
        DFT_last_dft_2 <= 'd0       ;
    end
    else begin
        if(mode == 'd3 || mode == 'd4 || mode == 'd5)begin
            case(dft_state)
                'd0:begin
                    DFT_rst_n_crl <= 1      ;
                    ASSR_first_finish <= 0  ; 
                    if(FIR_filter_finish_pre)begin
                        dft_state <= 'd1            ;
                        DFT_len_of_num <= 'd488     ;
                        DFT_addra_header[0] <= 'd0  ;
                        DFT_addra_header[1] <= 'd0  ;
                        DFT_en <= 1                 ;
                        
                        PE_control_0_dft <= 1       ;
                        dft_assr_num <= 'd1         ;
                    end          
                    else if(average_finish)begin
                        ASSR_en <= 0;
                    end                    
                end
                
                'd1:begin
                    if(db_level_ASSR > 'd1)begin
                        if(dft_assr_num == 'd3)begin
                            if(DFT_finish)begin
                                DFT_rst_n_crl <= 0  ;
                                DFT_en <= 0         ;
                                if((DFT_last_dft_2 > DFT_last_dft_1) && (DFT_last_dft_2 > DFT_last_dft))begin
                                    db_level_ASSR <= db_level_ASSR - 'd1;
                                    ASSR_en <= 1        ;
                                    dft_state <= 'd0    ;
                                    PE_control_0_dft <= 0   ;
                                    dft_assr_num <= 'd0 ;
                                    // just for debug
                                    ASSR_first_finish <= 1  ;
                                end
                                else begin
                                    ASSR_en <= 0        ;
                                    dft_state <= 'd2    ;
                                    PE_control_0_dft <= 0   ;
                                    dft_assr_num <= 'd0 ;
                                end
                            end
                            else begin
                                DFT_rst_n_crl <= 1  ;
                                DFT_en <= 1         ;
                            end
                        end
                        else if(dft_assr_num == 'd2)begin
                            if(DFT_finish)begin
                                DFT_rst_n_crl <= 0  ;
                                DFT_en <= 0         ;
                                DFT_last_dft_2 <= DFT_last_dft;
                                dft_assr_num <= 'd3 ;
                            end
                            else begin
                                DFT_rst_n_crl <= 1  ;
                                DFT_en <= 1         ;
                            end                            
                        end
                        else if(dft_assr_num == 'd1)begin
                            if(DFT_finish)begin
                                DFT_rst_n_crl <= 0  ;
                                DFT_en <= 0         ;
                                DFT_last_dft_1 <= DFT_last_dft  ;
                                dft_assr_num <= 'd2 ;
                            end
                            else begin
                                DFT_rst_n_crl <= 1  ;
                                DFT_en <= 1         ;
                            end
                        end
                    end
                    else begin
                        ASSR_en <= 0            ;
                        DFT_rst_n_crl <= 0      ;
                        dft_state <= 'd2        ;
                        ASSR_FINISH <= 1        ;
                        DFT_en <= 0             ;
                        PE_control_0_dft <= 0   ;
                    end
                end    
                
                'd2:begin
                    ASSR_FINISH <= 1        ;
                    dft_state <= dft_state  ;
                end
                
                default:  dft_state <= 'd0 ;
                
            endcase
        end
    end
end

always_ff @(posedge clk)begin
    if(!rst_n)begin
        ABR_state <= 'd0    ;
        ABR_FINISH <= 0     ;
    end
    else begin
        if(mode == 'd1)begin
            case(ABR_state)
            'd0:begin
                if(average_finish)begin
                    ABR_state <= 'd1    ;
                end
            end
            
            'd1:begin
                if(fir_en)begin
                    if(FIR_filter_finish)begin
                        ABR_state <= 'd2;
                    end
                end
                else begin
                    if(FIR_filter_finish)begin
                        ABR_state <= 'd3;
                    end                    
                end 
            end
            
            'd2:begin
                if(FIR_filter_finish)begin
                    ABR_state <= 'd3;
                end 
            end            

            'd3:begin
                if(Find_Local_maximum_last)begin
                    ABR_state <= 'd4;
                end 
            end
            
            'd4:begin
                if(Peak_choice_last)begin
                    ABR_state <= 'd5;
                end 
            end            
            
            'd5:begin
                if(self_check_last)begin
                    if(self_check_accept)begin
                        ABR_state <= 'd28   ;
                        ABR_FINISH <= 1     ;
                    end
                end
                else if(minmax_16bit_signed_last)begin
                        ABR_state <= 'd6;
                end
            end            
            
            'd6:begin
                if(conv_finish)begin
                    ABR_state <= 'd7    ;
                end 
            end            

            'd7:begin
                if(relu_last)begin
                    ABR_state <= 'd8    ;
                end 
            end

            'd8:begin
                if(max_pooling_last)begin
                    ABR_state <= 'd9    ;
                end 
            end 
            
            'd9:begin
                if(conv_finish)begin
                    ABR_state <= 'd10    ;
                end 
            end             
            
            'd10:begin
                if(relu_last)begin
                    ABR_state <= 'd11    ;
                end 
            end             
            
            'd11:begin
                if(max_pooling_last)begin
                    ABR_state <= 'd12    ;
                end 
            end             
            
            'd12:begin
                if(conv_finish)begin
                    ABR_state <= 'd13    ;
                end 
            end 
            
            'd13:begin
                if(relu_last)begin
                    ABR_state <= 'd14    ;
                end 
            end        
            
            'd14:begin
                if(void_conv_finish)begin
                    ABR_state <= 'd15    ;
                end 
            end 
            
            'd15:begin
                if(relu_last)begin
                    ABR_state <= 'd16    ;
                end 
            end            
            
            'd16:begin
                if(upsample_last)begin
                    ABR_state <= 'd17    ;
                end 
            end 
            
            'd17:begin
                if(conv_1d_finish)begin
                    ABR_state <= 'd18    ;
                end 
            end             
            
            'd18:begin
                if(void_conv_finish)begin
                    ABR_state <= 'd19    ;
                end 
            end                                                 
            
            'd19:begin
                if(relu_last)begin
                    ABR_state <= 'd20    ;
                end 
            end            
            
            'd20:begin
                if(upsample_last)begin
                    ABR_state <= 'd21    ;
                end 
            end 

            'd21:begin
                if(conv_1d_finish)begin
                    ABR_state <= 'd22    ;
                end 
            end 

            'd22:begin
                if(void_conv_finish)begin
                    ABR_state <= 'd23    ;
                end 
            end 

            'd23:begin
                if(relu_last)begin
                    ABR_state <= 'd24    ;
                end 
            end
                        
            'd24:begin
                if(void_conv_finish)begin
                    ABR_state <= 'd25    ;
                end 
            end 
            
            'd25:begin
                if(sigmoid_last)begin
                    ABR_state <= 'd26    ;
                end 
            end            
            
            'd26:begin
                if(Find_peak_last)begin
                    ABR_state <= 'd27    ;
                end 
            end            
            
            'd27:begin
                if(Peak_choice_last)begin
                    ABR_state <= 'd28    ;
                    ABR_FINISH <= 1     ;
                end 
            end            
            
            'd28:begin
                ABR_state <= 'd0    ;
                ABR_FINISH <= 1     ;
            end                                                 

            default:ABR_state <= 'd0    ;
            
            endcase
        end
    end
end


// Find_Local_maximum
always_comb begin
    if(!rst_n)begin
        Find_Local_maximum_doutb = 'd0;
    end
    else if(ABR_state == 'd3)begin
        if(fir_en)begin
            Find_Local_maximum_doutb = fir_ram_1_doutb;
        end
        else begin
            Find_Local_maximum_doutb = fir_ram_0_doutb;
        end
    end
    else begin
        Find_Local_maximum_doutb = 'd0;
    end
end

always_ff @(posedge clk)begin
    if(!rst_n)begin
        Find_Local_maximum_rst_n_crl <= 1   ;
        Find_Local_maximum_en <= 0          ;
    
        Find_Local_maximum_len <= 'd0       ;

        Find_Local_maximum_addra_header <= 'd0  ;
        Find_Local_maximum_addrb_header <= 'd0  ;      
    end
    else begin
        if((FIR_filter_finish && ABR_state == 'd2 && fir_en) || (FIR_filter_finish && ABR_state == 'd1 && (!fir_en)))begin
            Find_Local_maximum_en <= 1      ;
        
            Find_Local_maximum_len <= 'd128 ;
    
            Find_Local_maximum_addra_header <= 'd0;
            Find_Local_maximum_addrb_header <= 'd0;             
        end
        else if(Find_Local_maximum_last)begin
            Find_Local_maximum_en <= 0;
        end
    end
end

// Peak_choice
always_comb begin
    if(!rst_n)begin
        Peak_choice_doutb = 'd0;
    end
    else if((ABR_state == 'd4) || (ABR_state == 'd27))begin
        Peak_choice_doutb = activation_ram_doutb;
    end
    else begin
        Peak_choice_doutb = 'd0;
    end
end
always_ff @(posedge clk)begin
    if(!rst_n)begin
        Peak_choice_rst_n_crl <= 1;
        Peak_choice_en <= 0;
    
        Peak_choice_peak_len <= 'd0;
        Peak_choice_addrb_header <= 'd0;      
    end
    else if(Find_Local_maximum_last && ABR_state == 'd3)begin           //Find_peak_last
        Peak_choice_en <= 1;
        Peak_choice_peak_len <= Find_Local_maximum_peak_len;
        Peak_choice_addrb_header <= 'd0;
    end
    else if(Find_peak_last && ABR_state == 'd26)begin
        Peak_choice_en <= 1;
        Peak_choice_peak_len <= Find_peak_len;
        Peak_choice_addrb_header <= 'd0;        
    end
    else if(self_check_last && (!self_check_accept))begin
        Peak_choice_en <= 0;
        Peak_choice_rst_n_crl <= 0;
    end
    else begin
        Peak_choice_rst_n_crl <= 1;
    end
end

// self_check
always_ff @(posedge clk)begin
    if(!rst_n)begin
        self_check_rst_n_crl <= 1;
        self_check_en <= 0       ;    
        
        self_check_index_1_last <= 'd0;
        self_check_index_2_last <= 'd0;
        self_check_index_3_last <= 'd0;
    end
    else begin
        if(Peak_choice_last && ABR_state == 'd4)begin
            self_check_en <= 1       ;  
            self_check_index_1_last <= Peak_choice_index_1_last;
            self_check_index_2_last <= Peak_choice_index_2_last;
            self_check_index_3_last <= Peak_choice_index_3_last;
        end
        else if(self_check_last)begin
            self_check_en <= 0       ;
            self_check_rst_n_crl <= 0;
        end
    end
end

// minmax
always_comb begin
    if(!rst_n)begin
        minmax_16bit_signed_doutb = 'd0;
    end
    else if(ABR_state == 'd5 && !(self_check_accept))begin
        minmax_16bit_signed_doutb = average_ram_doutb;
    end
    else begin
        minmax_16bit_signed_doutb = 'd0;
    end
end


logic minmax_16bit_signed_index ;
always_ff @(posedge clk)begin
    if(!rst_n)begin
        minmax_16bit_signed_rst_n_crl <= 1;
        minmax_16bit_signed_en <= 0;
        minmax_16bit_signed_len <= 'd0;
        minmax_16bit_signed_min_data <= 'd0;
        minmax_16bit_signed_max_data <= 'd0;
        minmax_16bit_signed_addra_header <= 'd0;
        minmax_16bit_signed_addrb_header <= 'd0;
        
        minmax_16bit_signed_index <= 0;
    end
    else begin
        if(average_finish)begin
            minmax_16bit_signed_min_data <= average_min_data;
            minmax_16bit_signed_max_data <= average_max_data;
        end
        else if(self_check_last && (ABR_state == 'd5) && !(self_check_accept))begin
            minmax_16bit_signed_rst_n_crl <= 1  ;
            minmax_16bit_signed_en <= 1         ;
            minmax_16bit_signed_len <= 'd128    ;
//            minmax_16bit_signed_min_data <= average_min_data;
//            minmax_16bit_signed_max_data <= average_max_data;
            minmax_16bit_signed_addra_header <= 'd0 ;
            minmax_16bit_signed_addrb_header <= 'd0 ;
        end      
        else if(minmax_16bit_signed_last)begin
            minmax_16bit_signed_rst_n_crl <= 0  ;
            minmax_16bit_signed_en <= 0         ;
        end
        else begin
            minmax_16bit_signed_rst_n_crl <= 1 ;
        end
    end
end

// conv
always_comb begin
    if(!rst_n)begin
        conv_wea = 0    ;
        conv_last = 0   ;
    end
    else if(ABR_state == 'd6 || ABR_state == 'd9 || ABR_state == 'd12)begin
        conv_wea = PE_control_0_wea     ;
        conv_last = PE_control_0_last   ;
    end
    else begin
        conv_wea = 0    ;
        conv_last = 0   ;
    end
end

always_ff @(posedge clk)begin
    if(!rst_n)begin
        conv_rst_n_crl <= 1             ;
        conv_en <= 0                    ;   
        conv_len_of_coff <= 'd0         ;
        conv_len_of_num <= 'd0          ;
        conv_in_ch_num <= 'd0           ;
        conv_out_ch_num <= 'd0          ;
        conv_offset_num <= 'd0          ;
        conv_reduce_width_in <= 'd0     ;
        conv_addra_header[0] <= 'd0     ;
        conv_addra_header[1] <= 'd0     ;
        conv_out_address_header <= 'd0  ;
    end
    else begin
        if(minmax_16bit_signed_last && ABR_state == 'd5)begin
            conv_en <= 1                    ;
            conv_len_of_coff <= 'd40        ;
            conv_len_of_num <= 'd128        ;
            conv_in_ch_num <= 'd1           ;
            conv_out_ch_num <= 'd8          ;
            conv_offset_num <= 'd128        ;
            conv_reduce_width_in <= 'd1     ;// 这个是2**15
            conv_addra_header[0] <= 'd0     ;
            conv_addra_header[1] <= 'd0     ;
            conv_out_address_header <= 'd0  ;
        end
        else if(max_pooling_last && ABR_state == 'd8)begin
            conv_en <= 1                    ;
            conv_len_of_coff <= 'd640       ;
            conv_len_of_num <= 'd64         ;
            conv_in_ch_num <= 'd8           ;
            conv_out_ch_num <= 'd16         ;
            conv_offset_num <= 'd64         ;
            conv_reduce_width_in <= 'd2     ;// 这个是2**8
            conv_addra_header[0] <= 'd2048      ;
            conv_addra_header[1] <= 'd40        ;
            conv_out_address_header <= 'd1024   ;
        end
        else if(max_pooling_last && ABR_state == 'd11)begin
            conv_en <= 1                    ;
            conv_len_of_coff <= 'd2560      ;
            conv_len_of_num <= 'd32        ;
            conv_in_ch_num <= 'd16           ;
            conv_out_ch_num <= 'd32         ;
            conv_offset_num <= 'd32         ;
            conv_reduce_width_in <= 'd2     ;// 这个是2**8
            conv_addra_header[0] <= 'd2048  ;
            conv_addra_header[1] <= 'd680       ;
            conv_out_address_header <= 'd3072   ;
        end        
        else if(conv_finish)begin
            conv_en <= 0        ;
            conv_rst_n_crl <= 0 ;
        end
        else begin
            conv_rst_n_crl <= 1 ;
        end
    end
end

// relu
always_comb begin
    if(!rst_n)begin
        relu_doutb = 'd0    ;
    end
    else if((ABR_state == 'd7) || (ABR_state == 'd10) || (ABR_state == 'd13) || (ABR_state == 'd15) || 
            (ABR_state == 'd19) || (ABR_state == 'd23))begin
        relu_doutb = activation_ram_doutb;
    end
    else begin
        relu_doutb = 'd0;
    end
end

always_ff @(posedge clk)begin
    if(!rst_n)begin
        relu_rst_n_crl <= 1     ;
        relu_en <= 0            ;
        relu_len <= 'd0         ;
        relu_addra_header <= 'd0;
        relu_addrb_header <= 'd0;
    end
    else begin
        if(conv_finish && ABR_state == 'd6)begin
            relu_rst_n_crl <= 0     ;
            relu_en <= 1            ;
            relu_len <= 'd1024      ;
            relu_addra_header <= 'd0;
            relu_addrb_header <= 'd0;
        end
        else if(conv_finish && ABR_state == 'd9)begin
            relu_rst_n_crl <= 0     ;
            relu_en <= 1            ;
            relu_len <= 'd1024      ;
            relu_addra_header <= 'd1024;
            relu_addrb_header <= 'd1024;
        end
        else if(conv_finish && ABR_state == 'd12)begin
            relu_rst_n_crl <= 0     ;
            relu_en <= 1            ;
            relu_len <= 'd1024      ;
            relu_addra_header <= 'd3072;
            relu_addrb_header <= 'd3072;
        end
        else if(void_conv_finish && ABR_state == 'd14)begin
            relu_rst_n_crl <= 0     ;
            relu_en <= 1            ;
            relu_len <= 'd1024      ;
            relu_addra_header <= 'd2048 ;
            relu_addrb_header <= 'd2048 ;
        end
        else if(void_conv_finish && ABR_state == 'd18)begin
            relu_rst_n_crl <= 0     ;
            relu_en <= 1            ;
            relu_len <= 'd1024      ;
            relu_addra_header <= 'd4096 ;
            relu_addrb_header <= 'd4096 ;
        end
        else if(void_conv_finish && ABR_state == 'd22)begin
            relu_rst_n_crl <= 0     ;
            relu_en <= 1            ;
            relu_len <= 'd1024      ;
            relu_addra_header <= 'd2048 ;
            relu_addrb_header <= 'd2048 ;
        end          
        else if(relu_last)begin
            relu_rst_n_crl <= 0     ;
            relu_en <= 0            ;    
        end
        else begin
            relu_rst_n_crl <= 1     ;
        end
    end
end

// maxpooling
always_comb begin
    if(!rst_n)begin
        max_pooling_doutb = 'd0    ;
    end
    else if((ABR_state == 'd8) || (ABR_state == 'd11))begin
        max_pooling_doutb = activation_ram_doutb;
    end
    else begin
        max_pooling_doutb = 'd0;
    end
end

always_ff @(posedge clk)begin
    if(!rst_n)begin
        max_pooling_rst_n_crl <= 1      ;
        max_pooling_en <= 0             ;    
        
        max_pooling_addra_header <= 'd0 ;
        max_pooling_addrb_header <= 'd0 ;
        max_pooling_len <= 'd0          ;
    end
    else begin
        if(relu_last && ABR_state == 'd7)begin
            max_pooling_en <= 1             ;
            
            max_pooling_addra_header <= 'd2048 ;
            max_pooling_addrb_header <= 'd0 ;
            max_pooling_len <= 'd1024       ;
        end
        else if(relu_last && ABR_state == 'd10)begin
            max_pooling_en <= 1             ;
            
            max_pooling_addra_header <= 'd2048 ;// write
            max_pooling_addrb_header <= 'd1024 ;// read
            max_pooling_len <= 'd1024          ;
        end
        else if(max_pooling_last)begin
            max_pooling_rst_n_crl <= 0      ;
            max_pooling_en <= 0             ;            
        end
        else begin
            max_pooling_rst_n_crl <= 1     ;
        end        
    end
end

// v_conv



always_comb begin
    if(!rst_n)begin
        void_conv_wea = 0   ;
        void_conv_last = 0  ;
    end
    else if(ABR_state == 'd14 || ABR_state == 'd18 || ABR_state == 'd22 || ABR_state == 'd24)begin
        void_conv_wea = PE_control_0_wea;
        void_conv_last = PE_control_0_last  ;
    end
    else begin
        void_conv_wea = 0;
        void_conv_last = 0  ;
    end
end

always_ff @(posedge clk)begin
    if(!rst_n)begin
        void_conv_rst_n_crl <= 1;
        void_conv_en <= 0       ;    
        
        void_conv_len_of_coff <= 'd0;
        void_conv_len_of_num <= 'd0 ;
        void_conv_in_ch_num <= 'd0  ;
        void_conv_out_ch_num <= 'd0 ;
        void_conv_offset_num <= 'd0 ;
        void_conv_reduce_width_in <= 'd0;
        void_conv_addra_header[0] <= 'd0;
        void_conv_addra_header[1] <= 'd0;
        void_conv_out_address_header <= 'd0 ;
        
        PE_control_0_void_conv <= 0;
    end
    else begin
        if(relu_last && ABR_state == 'd13)begin
            void_conv_rst_n_crl <= 1;
            void_conv_en <= 1       ;    
            
            void_conv_len_of_coff <= 'd5120 ;
            void_conv_len_of_num <= 'd32    ;
            void_conv_in_ch_num <= 'd32     ;
            void_conv_out_ch_num <= 'd32    ;
            void_conv_offset_num <= 'd32    ;
            void_conv_reduce_width_in <= 'd2;
            void_conv_addra_header[0] <= 'd3072;
            void_conv_addra_header[1] <= 'd3240;
            void_conv_out_address_header <= 'd2048 ;
            
            PE_control_0_void_conv <= 1;        
        end
        else if(conv_1d_finish && ABR_state == 'd17)begin
            void_conv_rst_n_crl <= 1;
            void_conv_en <= 1       ;    
            
            void_conv_len_of_coff <= 'd2560 ;
            void_conv_len_of_num <= 'd64    ;
            void_conv_in_ch_num <= 'd32     ;
            void_conv_out_ch_num <= 'd16    ;
            void_conv_offset_num <= 'd64    ;
            void_conv_reduce_width_in <= 'd2;
            void_conv_addra_header[0] <= 'd1024;
            void_conv_addra_header[1] <= 'd8872;
            void_conv_out_address_header <= 'd4096 ;
            
            PE_control_0_void_conv <= 1;             
        end
        else if(conv_1d_finish && ABR_state == 'd21)begin
            void_conv_rst_n_crl <= 1;
            void_conv_en <= 1       ;
            
            void_conv_len_of_coff <= 'd640           ;
            void_conv_len_of_num <= 'd128           ;
            void_conv_in_ch_num <= 'd16             ;
            void_conv_out_ch_num <= 'd8             ;
            void_conv_offset_num <= 'd128           ;
            void_conv_reduce_width_in <= 'd2        ;
            void_conv_addra_header[0] <= 'd0        ;
            void_conv_addra_header[1] <= 'd11560    ;
            void_conv_out_address_header <= 'd2048  ;
            
            PE_control_0_void_conv <= 1;   
        end
        else if(relu_last && ABR_state == 'd23)begin
            void_conv_rst_n_crl <= 1;
            void_conv_en <= 1       ;
            
            void_conv_len_of_coff <= 'd40           ;
            void_conv_len_of_num <= 'd128           ;
            void_conv_in_ch_num <= 'd8              ;
            void_conv_out_ch_num <= 'd1             ;
            void_conv_offset_num <= 'd128           ;
            void_conv_reduce_width_in <= 'd2        ;
            void_conv_addra_header[0] <= 'd2048     ;
            void_conv_addra_header[1] <= 'd12200    ;
            void_conv_out_address_header <= 'd0     ;
            
            PE_control_0_void_conv <= 1;   
        end         
        else if(void_conv_finish)begin
            void_conv_rst_n_crl <= 0    ;
            void_conv_en <= 0           ;   
            PE_control_0_void_conv <= 0 ;            
        end
        else begin
            void_conv_rst_n_crl <= 1     ;
        end
    end
end

// up
always_comb begin
    if(!rst_n)begin
        upsample_doutb = 'd0;
    end
    else if(ABR_state == 'd16 || ABR_state == 'd20)begin
        upsample_doutb = activation_ram_doutb;
    end
    else begin
        upsample_doutb = 'd0;
    end
end

always_ff @(posedge clk)begin
    if(!rst_n)begin
        upsample_rst_n_crl <= 1;
        upsample_en <= 0       ;    
        
        upsample_len <= 'd0;
        upsample_addra_header <= 'd0;
        upsample_addrb_header <= 'd0;
    end
    else if(relu_last && ABR_state == 'd15)begin
        upsample_en <= 1       ;    
        
        upsample_len <= 'd1024;
        upsample_addra_header <= 'd3072;
        upsample_addrb_header <= 'd2048;
    end
    else if(relu_last && ABR_state == 'd19)begin
        upsample_en <= 1       ;    
        
        upsample_len <= 'd1024;
        upsample_addra_header <= 'd2048;
        upsample_addrb_header <= 'd4096;
    end    
    else if(upsample_last)begin
        upsample_rst_n_crl <= 0;
        upsample_en <= 0       ;
    end
    else begin
        upsample_rst_n_crl <= 1;
    end
end

// conv_1d
always_comb begin
    if(!rst_n)begin
        conv_1d_wea = 0;
        conv_1d_last = 0;
    end
    else if(ABR_state == 'd17 || ABR_state == 'd21)begin
        conv_1d_wea = PE_control_0_wea;
        conv_1d_last = PE_control_0_last  ;
    end
    else begin
        conv_1d_wea = 0;
        conv_1d_last = 0;
    end
end

always_ff @(posedge clk)begin
    if(!rst_n)begin
        conv_1d_rst_n_crl <= 1;
        conv_1d_en <= 0       ;    
        
        conv_1d_len_of_coff <= 'd0  ;
        conv_1d_len_of_num <= 'd0   ;
        conv_1d_in_ch_num <= 'd0    ;
        conv_1d_out_ch_num <= 'd0   ;
        conv_1d_offset_num <= 'd0   ;
        conv_1d_reduce_width_in <= 'd0  ;
        conv_1d_addra_header[0] <= 'd0  ;
        conv_1d_addra_header[1] <= 'd0  ;
        conv_1d_out_address_header <= 'd0;
    end
    else if (upsample_last && ABR_state == 'd16)begin
        conv_1d_en <= 1       ;    
        
        conv_1d_len_of_coff <= 'd512  ;
        conv_1d_len_of_num <= 'd64   ;
        conv_1d_in_ch_num <= 'd32    ;
        conv_1d_out_ch_num <= 'd16   ;
        conv_1d_offset_num <= 'd64   ;
        conv_1d_reduce_width_in <= 'd2  ;
        conv_1d_addra_header[0] <= 'd3072;
        conv_1d_addra_header[1] <= 'd8360   ;
        conv_1d_out_address_header <= 'd2048;
    end
    else if (upsample_last && ABR_state == 'd20)begin
        conv_1d_en <= 1       ;    
        
        conv_1d_len_of_coff <= 'd128  ;
        conv_1d_len_of_num <= 'd128   ;
        conv_1d_in_ch_num <= 'd16    ;
        conv_1d_out_ch_num <= 'd8   ;
        conv_1d_offset_num <= 'd128   ;
        conv_1d_reduce_width_in <= 'd2  ;
        conv_1d_addra_header[0] <= 'd2048;
        conv_1d_addra_header[1] <= 'd11432   ;
        conv_1d_out_address_header <= 'd1024 ;
    end    
    else if(conv_1d_finish)begin
        conv_1d_rst_n_crl <= 0;
        conv_1d_en <= 0       ;
    end
    else begin
        conv_1d_rst_n_crl <= 1;
    end    
end

// sigmoid
always_comb begin
    if(!rst_n)begin
        sigmoid_doutb = 'd0;
    end
    else if(ABR_state == 'd25)begin
        sigmoid_doutb = activation_ram_doutb;
    end
    else begin
        sigmoid_doutb = 'd0;
    end
end

always_ff @(posedge clk)begin
    if(!rst_n)begin
        sigmoid_rst_n_crl <= 1  ;
        sigmoid_en <= 0         ;    
        
        sigmoid_len <= 'd0      ;
        sigmoid_addra_header <= 'd0;
        sigmoid_addrb_header <= 'd0;
    end
    else if(void_conv_finish && ABR_state == 'd24)begin
            sigmoid_rst_n_crl <= 1  ;
            sigmoid_en <= 1         ;    
            
            sigmoid_len <= 'd1024      ;
            sigmoid_addra_header <= 'd0;
            sigmoid_addrb_header <= 'd0;
    end
    else if(sigmoid_last)begin
        sigmoid_rst_n_crl <= 0;
        sigmoid_en <= 0       ;
    end
    else begin
        sigmoid_rst_n_crl <= 1;
    end 
end

// Find_peak
always_comb begin
    if(!rst_n)begin
        Find_peak_doutb = 'd0;
    end
    else if(ABR_state == 'd26)begin
        Find_peak_doutb = activation_ram_doutb;
    end
    else begin
        Find_peak_doutb = 'd0;
    end
end

always_ff @(posedge clk)begin
    if(!rst_n)begin
        Find_peak_rst_n_crl <= 1   ;
        Find_peak_en <= 0          ;
    
        Find_peak_len <= 'd0       ;

        Find_peak_addra_header <= 'd0  ;
        Find_peak_addrb_header <= 'd0  ;
    end
    else if(FIR_filter_finish && ABR_state == 'd2)begin
            Find_peak_en <= 1       ;
            Find_peak_len <= 'd128  ;
            Find_peak_addra_header <= 'd0   ;
            Find_peak_addrb_header <= 'd0   ;
    end
    else if(sigmoid_last && ABR_state == 'd25)begin
        Find_peak_en <= 1       ;
        Find_peak_len <= 'd128  ;
        Find_peak_addra_header <= 'd0   ;
        Find_peak_addrb_header <= 'd0   ;
    end
    else if(Find_peak_last)begin
        Find_peak_en <= 0       ;
        Find_peak_rst_n_crl <= 0;
    end
    else begin
        Find_peak_rst_n_crl <= 1;
    end
end

//always_ff @(posedge clk)begin
//    if(!rst_n)begin
//        output_io_rst_n_crl <= 1;
//        output_io_en <= 0       ;
//    end
//    else if(self_check_last && (ABR_state == 'd5) && self_check_accept)begin
//        output_io_en <= 1       ;
//    end
//    else if(Peak_choice_last && ABR_state == 'd27)begin
//        output_io_en <= 1       ;
//    end
//    else if(output_io_last)begin
//        output_io_en <= 0       ;
//        output_io_rst_n_crl <= 0;
//    end
//    else begin
//        output_io_rst_n_crl <= 1;
//    end
//end
//ila_average u_ila_average (
//	.clk(clk_200), // input wire clk

//	.probe0(average_wea), // input wire [0:0]  probe0  
//	.probe1(average_addra), // input wire [8:0]  probe1 
//	.probe2(average_dina), // input wire [31:0]  probe2 
//	.probe3(average_addrb), // input wire [8:0]  probe3 
//	.probe4(average_doutb), // input wire [31:0]  probe4 
//	.probe5(average_average_time), // input wire [12:0]  probe5 
//	.probe6(AERP_first_finish_next), // input wire [0:0]  probe6  average_Sum_up
//	.probe7(average_num_1), // input wire [15:0]  probe7 
//	.probe8(average_time_cnt), // input wire [11:0]  probe8
//    .probe9(average_last), // input wire [0:0]  probe9 
//	.probe10(average_finish), // input wire [0:0]  probe10
//	.probe11(corr_cnt), // input wire [2:0]  probe11 
//	.probe12(corr_state_mode_2), // input wire [4:0]  probe12 
//	.probe13(corr_state_mode_2_cnt), // input wire [4:0]  probe13 
//	.probe14(ASSR_first_finish), // input wire [0:0]  probe14 
//	.probe15(ASSR_FINISH), // input wire [0:0]  probe15 
//	.probe16(corr_average_time), // input wire [4:0]  probe16 
//	.probe17(corr_max_index), // input wire [9:0]  probe17 
//	.probe18(corr_max_index_final), // input wire [9:0]  probe18 
//	.probe19(corr_finish), // input wire [0:0]  probe19	
//	.probe20(average_addrb_spi), // input wire [8:0]  probe20 
//	.probe21(average_doutb_spi), // input wire [15:0]  probe21 
//	.probe22(average_ram_wea), // input wire [0:0]  probe22 
//	.probe23(average_ram_addra), // input wire [8:0]  probe23 
//	.probe24(average_ram_dina), // input wire [31:0]  probe24	
//	.probe25(average_ram_1_wea), // input wire [0:0]  probe25 
//	.probe26(average_ram_1_addra), // input wire [8:0]  probe26 
//	.probe27(average_ram_1_dina), // input wire [31:0]  probe27 
//	.probe28(average_ram_1_addrb), // input wire [8:0]  probe28 
//	.probe29(average_ram_1_doutb), // input wire [31:0]  probe29 
//	.probe30(average_ram_2_wea), // input wire [0:0]  probe30 
//	.probe31(average_ram_2_addra), // input wire [8:0]  probe31 
//	.probe32(average_ram_2_dina), // input wire [31:0]  probe32 
//	.probe33(average_ram_2_addrb), // input wire [8:0]  probe33 
//	.probe34(average_ram_2_doutb) // input wire [31:0]  probe34	
//); 

endmodule
