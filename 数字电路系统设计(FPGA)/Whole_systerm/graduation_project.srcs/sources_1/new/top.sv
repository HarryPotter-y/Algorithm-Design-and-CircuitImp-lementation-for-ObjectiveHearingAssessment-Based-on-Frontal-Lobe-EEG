`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/10 00:03:29
// Design Name: 
// Module Name: top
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


module top
#(weight_len = 12240, fir_abr_pre_len = 25, rom_abr_fir_bd_len = 40, dft_36hz_len = 976, dft_38hz_len = 976, 
dft_40hz_len = 976, dft_42hz_len = 976, dft_44hz_len = 976, fir_36_len = 22, fir_38_len = 22, fir_40_len = 22,
fir_42_len = 22, fir_44_len = 22, sin_36_len = 27, sin_38_len = 25, sin_40_len = 24, sin_42_len = 23, sin_44_len = 22)
(
    input logic clk         ,
    input logic en          ,
    input logic rst_n       ,
    input logic [2:0]mode   ,
    // 1 ABR一三五波检测; 2 ABR阈值检测; 3 36HZ; 4 38HZ; 5 40HZ; 6 42HZ; 7 44HZ;
    output logic finish
    );
    logic clk_rom_488_test              ;
    logic [8 : 0] addrout_rom_488_test  ;
    logic [15 : 0] dout_rom_488_test    ;
    // ROM 测试
    rom_488_test u_rom_488_test (
      .clka(clk_rom_488_test)       ,    // input wire clka
      .addra(addrout_rom_488_test)  ,    // input wire [8 : 0] addra
      .douta(dout_rom_488_test)          // output wire [15 : 0] douta
    );

    logic clk_rom_128_test              ;
    logic [8 : 0] addrout_rom_128_test  ;
    logic [15 : 0] dout_rom_128_test    ;    
    rom_128_test u_rom_128_test (
      .clka(clk_rom_128_test)       ,    // input wire clka
      .addra(addrout_rom_128_test)  ,    // input wire [6 : 0] addra
      .douta(dout_rom_128_test)          // output wire [15 : 0] douta
    );
    // rom_ram例化
    logic clk_rom_ram_array[24:0]           ;
    logic [6:0]wea_rom_ram_array            ;
    logic [8:0]addra_rom_ram_array[6:0]     ;// 写入数据地址
    logic signed[15:0]dina_rom_ram_array[6:0]     ;// 写入数据
    logic [13:0]addrb_rom_ram_array[24:0]   ;// 读出数据地址
    logic signed[15:0]doutb_rom_ram_array[24:0]   ;// 读出数据
    
    rom_ram_array u_rom_ram_array(
        .clk(clk_rom_ram_array)         ,
        .addra(addra_rom_ram_array)     ,
        .wea(wea_rom_ram_array)         ,
        .dina(dina_rom_ram_array)       ,
        .addrb(addrb_rom_ram_array)     ,
        .doutb(doutb_rom_ram_array)   
    );    
    
    // 平均叠加控制字以及例化
    logic [29:0]cw_average_128                                      ;
    assign cw_average_128 = 30'b1_0000_00000_000000000_0010000000_0 ;
    localparam cw_average_128_len = 30                              ;
    
    logic [29:0]cw_average_488                                      ;
    assign cw_average_488 = 30'b1_0000_00001_000000000_0111101000_0 ;
    localparam cw_average_488_len = 30                              ;
    
    localparam special_average = 24                     ;
    localparam average_time_para = 4;


    logic average_clk                 ;
    logic average_en                  ;
    logic [7:0]average_time           ;
    logic [9:0]average_len            ;
    logic signed[15:0]average_data_in ;
    logic [8:0]average_addra_header  ;
    logic [8:0]average_addra         ;// output
    logic signed[15:0]average_dina   ;// output
    logic [13:0]average_addrb                ;// 读出数据地址
    logic signed[15:0]average_doutb          ;// 读出数据
    logic [7:0]average_average_time_cnt      ;// output
    logic average_finish             ;// output   
    logic average_finish_finish     ;
    
    assign average_time = average_time_para;
    average u_average(
        .clk(average_clk)                   ,
        .rst_n(rst_n)               ,
        .en(average_en)                     ,
        .average_time(average_time)         ,
        .len(average_len)                   ,
        .data_in(average_data_in)           ,
        .addra_header(average_addra_header) ,
        .addra(average_addra)               ,// output
        .dina(average_dina)                 ,// output
        .addrb(average_addrb)        ,// 读出数据地址
        .doutb(average_doutb)   ,// 读出数据        
        .average_time_cnt(average_average_time_cnt),// output
        .finish(average_finish)             ,// output
        .finish_finish(average_finish_finish)
    );
    
    // 平均叠加功能实现
    logic [7:0]pipeline_state;
    logic [2:0]fir_state    ;
    always_comb begin
        if(mode == 'd1 || mode == 'd2)begin
            average_data_in = dout_rom_128_test;
            if(!en | average_finish_finish)begin
                 clk_rom_128_test = 0 ;
                 average_clk = 0      ;
            end
            else begin
                clk_rom_128_test = clk  ;
                average_clk = clk       ;
            end
        end
        else if(mode == 'd3 || mode == 'd4 || mode == 'd5 || mode == 'd6 || mode == 'd7)begin
            average_data_in = dout_rom_488_test;
            if(!en | average_finish_finish)begin
                 clk_rom_488_test = 0 ;
                 average_clk = 0      ;
            end
            else begin
                clk_rom_488_test = clk  ;
                average_clk = clk       ;
            end            
        end
        else begin
            clk_rom_128_test = 0 ;
            clk_rom_488_test = 0 ;
            average_clk = 0      ;
            average_data_in = 'd0;
        end
    end

    always_comb begin
        if(en && !average_finish_finish && average_en)begin
            if(mode == 'd1 || mode == 'd2)begin
                clk_rom_ram_array[cw_average_128[24:20]] = clk;
                wea_rom_ram_array[cw_average_128[24:20]] = 1'b1;
                addra_rom_ram_array[cw_average_128[24:20]] = average_addra;
                dina_rom_ram_array[cw_average_128[24:20]] = average_dina  ;
                addrb_rom_ram_array[cw_average_128[24:20]] = average_addrb;
                average_doutb = doutb_rom_ram_array[cw_average_128[24:20]];
            end
            else if(mode == 'd3 || mode == 'd4 || mode == 'd5 || mode == 'd6 || mode == 'd7)begin
                clk_rom_ram_array[cw_average_488[24:20]] = clk  ;
                wea_rom_ram_array[cw_average_488[24:20]] = 1'b1 ;
                addra_rom_ram_array[cw_average_488[24:20]] = average_addra;
                dina_rom_ram_array[cw_average_488[24:20]] = average_dina  ;
                addrb_rom_ram_array[cw_average_488[24:20]] = average_addrb;
                average_doutb = doutb_rom_ram_array[cw_average_488[24:20]];                    
            end
            else begin
                clk_rom_ram_array[cw_average_128[24:20]] = 0    ;
                wea_rom_ram_array[cw_average_128[24:20]] = 1'b0;
                addra_rom_ram_array[cw_average_128[24:20]] = 'd0;
                dina_rom_ram_array[cw_average_128[24:20]] = 'd0 ;
                addrb_rom_ram_array[cw_average_128[24:20]] = 'd0;
                clk_rom_ram_array[cw_average_488[24:20]] = 0    ;
                wea_rom_ram_array[cw_average_488[24:20]] = 1'b0;
                addra_rom_ram_array[cw_average_488[24:20]] = 'd0;
                dina_rom_ram_array[cw_average_488[24:20]] = 'd0 ;
                addrb_rom_ram_array[cw_average_488[24:20]] = 'd0;                
                average_doutb = 'd0;                     
            end
        end
        else if(en && average_finish_finish && FIR_filter_en)begin
            // 开启滤波器
            if(mode == 'd1 || mode == 'd2)begin
                clk_rom_ram_array[cw_average_128[24:20]] = clk  ;
                wea_rom_ram_array[cw_average_128[24:20]] = 1'b0 ;
                addra_rom_ram_array[cw_average_128[24:20]] = 'd0;
                dina_rom_ram_array[cw_average_128[24:20]] = 'd0 ;
                addrb_rom_ram_array[cw_average_128[24:20]] = pe_crl_addrb_rom_ram_array_data[0];
                pe_crl_doutb_rom_ram_array_data[0] = doutb_rom_ram_array[cw_average_128[24:20]];
                average_doutb = 'd0;
            end
            else if(mode == 'd3 || mode == 'd4 || mode == 'd5 || mode == 'd6 || mode == 'd7)begin
                clk_rom_ram_array[cw_average_488[24:20]] = clk  ;
                wea_rom_ram_array[cw_average_488[24:20]] = 1'b0 ;
                addra_rom_ram_array[cw_average_488[24:20]] = average_addra;
                dina_rom_ram_array[cw_average_488[24:20]] = average_dina  ;
                addrb_rom_ram_array[cw_average_488[24:20]] = pe_crl_addrb_rom_ram_array_data[0];
                pe_crl_doutb_rom_ram_array_data[0] = doutb_rom_ram_array[cw_average_488[24:20]];
                average_doutb = 'd0;
            end
            else begin
                clk_rom_ram_array[cw_average_128[24:20]] = 0    ;
                wea_rom_ram_array[cw_average_128[24:20]] = 1'b0 ;
                addra_rom_ram_array[cw_average_128[24:20]] = 'd0;
                dina_rom_ram_array[cw_average_128[24:20]] = 'd0 ;
                addrb_rom_ram_array[cw_average_128[24:20]] = 'd0;
                clk_rom_ram_array[cw_average_488[24:20]] = 0    ;
                wea_rom_ram_array[cw_average_488[24:20]] = 1'b0;
                addra_rom_ram_array[cw_average_488[24:20]] = 'd0;
                dina_rom_ram_array[cw_average_488[24:20]] = 'd0 ;
                addrb_rom_ram_array[cw_average_488[24:20]] = 'd0;                
                average_doutb = 'd0;                     
            end   
        end
        else begin
            clk_rom_ram_array[cw_average_128[24:20]] = 1'b0 ;
            wea_rom_ram_array[cw_average_128[24:20]] = 1'b0 ;
            addra_rom_ram_array[cw_average_128[24:20]] = 'd0;
            dina_rom_ram_array[cw_average_128[24:20]] = 'd0 ;
            addrb_rom_ram_array[cw_average_128[24:20]] = 'd0;
            clk_rom_ram_array[cw_average_488[24:20]] = 1'b0 ;
            wea_rom_ram_array[cw_average_488[24:20]] = 1'b0 ;
            addra_rom_ram_array[cw_average_488[24:20]] = 'd0;
            dina_rom_ram_array[cw_average_488[24:20]] = 'd0 ;
            addrb_rom_ram_array[cw_average_488[24:20]] = 'd0;
            average_doutb = 'd0 ;
        end
    end

    always_comb begin
        if(en && average_finish_finish && FIR_filter_en)begin
            clk_rom_ram_array[2] = clk  ;
            wea_rom_ram_array[2] = 1'b1 ;
            addra_rom_ram_array[2] = pe_crl_addra_rom_ram_array[0];// 写入数据地址
            dina_rom_ram_array[2] = pe_crl_dina_rom_ram_array[0]  ;// 写入数据
//            addrb_rom_ram_array[2]   ;// 读出数据地址
//            logic signed[15:0]doutb_rom_ram_array[2]   ;// 读出数据            
        end
        else begin
            clk_rom_ram_array[2] = 0    ;
            wea_rom_ram_array[2] = 1'b0 ;
            addra_rom_ram_array[2] = 'd0;// 写入数据地址
            dina_rom_ram_array[2] = 'd0 ;// 写入数据            
        end
    end

    always_comb begin
        if(en && average_finish_finish && FIR_filter_en)begin
            if(mode == 'd1 || mode == 'd2)begin
                clk_rom_ram_array[8] = clk  ;
                addrb_rom_ram_array[8] = pe_crl_addrb_rom_ram_array_weight[0];
                clk_rom_ram_array[15] = 0  ;
                addrb_rom_ram_array[15] = 'd0;           
                clk_rom_ram_array[16] = 0  ;
                addrb_rom_ram_array[16] = 'd0;   
                clk_rom_ram_array[17] = 0  ;
                addrb_rom_ram_array[17] = 'd0;   
                clk_rom_ram_array[18] = 0  ;
                addrb_rom_ram_array[18] = 'd0;   
                clk_rom_ram_array[19] = 0  ;
                addrb_rom_ram_array[19] = 'd0;                                                                        
                pe_crl_doutb_rom_ram_array_weight[0] = doutb_rom_ram_array[8];
            end   
            else if(mode == 'd3)begin
                clk_rom_ram_array[15] = clk  ;
                addrb_rom_ram_array[15] = pe_crl_addrb_rom_ram_array_weight[0];
                pe_crl_doutb_rom_ram_array_weight[0] = doutb_rom_ram_array[15];
                clk_rom_ram_array[8] = 0  ;
                addrb_rom_ram_array[8] = 'd0;           
                clk_rom_ram_array[16] = 0  ;
                addrb_rom_ram_array[16] = 'd0;   
                clk_rom_ram_array[17] = 0  ;
                addrb_rom_ram_array[17] = 'd0;   
                clk_rom_ram_array[18] = 0  ;
                addrb_rom_ram_array[18] = 'd0;   
                clk_rom_ram_array[19] = 0  ;
                addrb_rom_ram_array[19] = 'd0;                  
            end   
            else if(mode == 'd4)begin
                clk_rom_ram_array[16] = clk  ;
                addrb_rom_ram_array[16] = pe_crl_addrb_rom_ram_array_weight[0];
                pe_crl_doutb_rom_ram_array_weight[0] = doutb_rom_ram_array[16];     
                clk_rom_ram_array[8] = 0  ;
                addrb_rom_ram_array[8] = 'd0;           
                clk_rom_ram_array[15] = 0  ;
                addrb_rom_ram_array[15] = 'd0;   
                clk_rom_ram_array[17] = 0  ;
                addrb_rom_ram_array[17] = 'd0;   
                clk_rom_ram_array[18] = 0  ;
                addrb_rom_ram_array[18] = 'd0;   
                clk_rom_ram_array[19] = 0  ;
                addrb_rom_ram_array[19] = 'd0;                                  
            end
            else if(mode == 'd5)begin
                clk_rom_ram_array[17] = clk  ;
                addrb_rom_ram_array[17] = pe_crl_addrb_rom_ram_array_weight[0];
                pe_crl_doutb_rom_ram_array_weight[0] = doutb_rom_ram_array[17];                    
                clk_rom_ram_array[8] = 0  ;
                addrb_rom_ram_array[8] = 'd0;           
                clk_rom_ram_array[15] = 0  ;
                addrb_rom_ram_array[15] = 'd0;   
                clk_rom_ram_array[16] = 0  ;
                addrb_rom_ram_array[16] = 'd0;   
                clk_rom_ram_array[18] = 0  ;
                addrb_rom_ram_array[18] = 'd0;   
                clk_rom_ram_array[19] = 0  ;
                addrb_rom_ram_array[19] = 'd0;                   
            end                
            else if(mode == 'd6)begin
                clk_rom_ram_array[18] = clk  ;
                addrb_rom_ram_array[18] = pe_crl_addrb_rom_ram_array_weight[0];
                pe_crl_doutb_rom_ram_array_weight[0] = doutb_rom_ram_array[18];
                clk_rom_ram_array[8] = 0  ;
                addrb_rom_ram_array[8] = 'd0;           
                clk_rom_ram_array[15] = 0  ;
                addrb_rom_ram_array[15] = 'd0;   
                clk_rom_ram_array[16] = 0  ;
                addrb_rom_ram_array[16] = 'd0;   
                clk_rom_ram_array[17] = 0  ;
                addrb_rom_ram_array[17] = 'd0;   
                clk_rom_ram_array[19] = 0  ;
                addrb_rom_ram_array[19] = 'd0;                                      
            end                
            else if(mode == 'd7)begin
                clk_rom_ram_array[19] = clk  ;
                addrb_rom_ram_array[19] = pe_crl_addrb_rom_ram_array_weight[0];
                pe_crl_doutb_rom_ram_array_weight[0] = doutb_rom_ram_array[19];
                clk_rom_ram_array[8] = 0  ;
                addrb_rom_ram_array[8] = 'd0;           
                clk_rom_ram_array[15] = 0  ;
                addrb_rom_ram_array[15] = 'd0;   
                clk_rom_ram_array[16] = 0  ;
                addrb_rom_ram_array[16] = 'd0;   
                clk_rom_ram_array[17] = 0  ;
                addrb_rom_ram_array[17] = 'd0;   
                clk_rom_ram_array[18] = 0  ;
                addrb_rom_ram_array[18] = 'd0;                                      
            end                               
            else begin
                clk_rom_ram_array[8] = 0  ;
                addrb_rom_ram_array[8] = 'd0;
                clk_rom_ram_array[15] = 0  ;
                addrb_rom_ram_array[15] = 'd0;
                clk_rom_ram_array[16] = 0  ;
                addrb_rom_ram_array[16] = 'd0;
                clk_rom_ram_array[17] = 0  ;
                addrb_rom_ram_array[17] = 'd0;
                clk_rom_ram_array[18] = 0  ;
                addrb_rom_ram_array[18] = 'd0;
                clk_rom_ram_array[19] = 0  ;
                addrb_rom_ram_array[19] = 'd0;                                                            
                pe_crl_doutb_rom_ram_array_weight[0] = 'd0;                        
            end
        end
        else begin
            clk_rom_ram_array[8] = 0  ;
            addrb_rom_ram_array[8] = 'd0;
            clk_rom_ram_array[15] = 0  ;
            addrb_rom_ram_array[15] = 'd0;
            clk_rom_ram_array[16] = 0  ;
            addrb_rom_ram_array[16] = 'd0;
            clk_rom_ram_array[17] = 0  ;
            addrb_rom_ram_array[17] = 'd0;
            clk_rom_ram_array[18] = 0  ;
            addrb_rom_ram_array[18] = 'd0;
            clk_rom_ram_array[19] = 0  ;
            addrb_rom_ram_array[19] = 'd0;                                                            
            pe_crl_doutb_rom_ram_array_weight[0] = 'd0;        
        end
    end


    integer i;
    integer j;
    logic average_state;// 用于数据地址等的配置
   always_ff @(posedge clk or negedge rst_n)begin
        if(!rst_n)begin  
            addrout_rom_128_test <= 'd0   ;
            addrout_rom_488_test <= 'd0   ;
            
            average_en <= 'd0           ;
            average_len <= 'd0          ;
            average_addra_header <= 'd0 ;
            
            average_state <= 0;
        end
        else if(average_finish_finish == 1)begin
            average_en <= 'd0           ;
            average_len <= 'd0          ;
            average_addra_header <= 'd0 ;           
        end
        else if(en)begin
            if(average_state == 0)begin
                if(mode == 'd1 || mode == 'd2)begin
                    if(cw_average_128[29] == 1)begin
                        if(cw_average_128[28:25] == 4'b0000)begin
                            average_en <= 1'b1      ;
                            average_len <= cw_average_128[10:1] ;
                            average_addra_header <= cw_average_128[19:11]   ;                    
                            average_state <= 1;
                        end
                    end
                end
                else if(mode == 'd3 || mode == 'd4 || mode == 'd5 || mode == 'd6 || mode == 'd7)begin
                    if(average_state == 0)begin
                        if(cw_average_488[29] == 1)begin
                            if(cw_average_488[28:25] == 4'b0000)begin
                                average_en <= 1'b1      ;
                                average_len <= cw_average_488[10:1] ;
                                average_addra_header <= cw_average_488[19:11]   ;                                               
                                average_state <= 1;
                            end
                        end
                    end                
                end
            end
            else if(average_state == 1)begin
                if(mode == 'd1 || mode == 'd2)begin
                    if(addrout_rom_128_test < 'd127)begin
                        addrout_rom_128_test <= addrout_rom_128_test + 1'b1;
                    end
                    else if(addrout_rom_128_test >= 'd127 && average_finish_finish != 1)begin
                        addrout_rom_128_test <= 'd0;
                    end
                    else begin
                        addrout_rom_128_test <= addrout_rom_128_test;
                    end
                end
                else if(mode == 'd3 || mode == 'd4 || mode == 'd5 || mode == 'd6 || mode == 'd7)begin
                    if(addrout_rom_488_test < 'd487)begin
                        addrout_rom_488_test <= addrout_rom_488_test + 1'b1;
                    end
                    else if(addrout_rom_488_test >= 'd487 && average_finish_finish != 1)begin
                        addrout_rom_488_test <= 'd0;
                    end
                    else begin
                        addrout_rom_488_test <= addrout_rom_488_test;
                    end                
                end
            end
        end
        else begin
            addrout_rom_128_test <= addrout_rom_128_test   ;
            addrout_rom_488_test <= addrout_rom_488_test   ;
            average_en <= average_en            ;
            average_len <= average_len          ;
            average_addra_header <= average_addra_header ;
            
            average_state <= average_state;
        end
   end    

    logic pe_crl_clk_all                     ;//input
    logic [2:0]pe_crl_clk                    ;//input
    logic pe_crl_en_all                      ;//input
    logic [2:0]pe_crl_en                     ;//input
    logic pe_crl_rst_n                       ;//input
    logic [2:0]pe_crl_rst_n_pipeline         ;//input
    
    logic [6:0]pe_crl_pe_header[2:0]         ;//input
    logic [2:0]pe_crl_mode                   ;//input
    logic [2:0]pe_crl_ready                  ;//input
    logic [2:0]pe_crl_valid                  ;//output
    logic [2:0]pe_crl_hold                   ;//input
    logic [13:0]pe_crl_Head_address_1[2:0]   ;//input
    logic [13:0]pe_crl_Head_address_2[2:0]   ;//input
    logic [12:0]pe_crl_len[2:0]              ;//input
    logic [13:0]pe_crl_out_address[2:0]      ;//input
    logic [3:0]pe_crl_reduce_width[2:0]      ;//input
    logic [2:0]pe_crl_reduce_sign            ;//input
//    output logic [3:0]pe_available          ,
    
    logic [8:0]pe_crl_addra_rom_ram_array[2:0]              ;// 写入数据地址//output
    logic [15:0]pe_crl_dina_rom_ram_array[2:0]              ;// 写入数据//output
    logic [13:0]pe_crl_addrb_rom_ram_array_data[2:0]        ;// 读出数据地址//output
    logic [13:0]pe_crl_addrb_rom_ram_array_weight[2:0]      ;// 读出数据地址//output
    logic signed[15:0]pe_crl_doutb_rom_ram_array_data[2:0]   ;// 读出数据//input
    logic signed[15:0]pe_crl_doutb_rom_ram_array_weight[2:0] ;// 读出数据//input
    
    logic [2:0]pe_crl_mul_mac                              ;//input
    logic [2:0]pe_crl_read_mul_mac_finish                  ;//output
    logic signed[15:0]pe_crl_result[2:0]                   ;//output
    
    assign pe_crl_rst_n = rst_n;
    
pe_crl u_pe_crl
(
    .clk_all(pe_crl_clk_all)            ,
    .clk(pe_crl_clk)                    ,
    .en_all(pe_crl_en_all)              ,
    .en(pe_crl_en)                      ,
    .rst_n(pe_crl_rst_n)                ,
    .rst_n_pipeline(pe_crl_rst_n_pipeline),
    
    .pe_header(pe_crl_pe_header)         ,
    .mode(pe_crl_mode)                   ,
    .ready(pe_crl_ready)                 ,
    .valid(pe_crl_valid)                 ,
    .hold(pe_crl_hold)                   ,
    .Head_address_1(pe_crl_Head_address_1)   ,
    .Head_address_2(pe_crl_Head_address_2)   ,
    .len(pe_crl_len)              ,
    .out_address(pe_crl_out_address)        ,
    .reduce_width(pe_crl_reduce_width)      ,
    .reduce_sign(pe_crl_reduce_sign)        ,
//    output logic [3:0]pe_available          ,
    
    .addra_rom_ram_array(pe_crl_addra_rom_ram_array)            ,// 写入数据地址
    .dina_rom_ram_array(pe_crl_dina_rom_ram_array)              ,// 写入数据
    .addrb_rom_ram_array_data(pe_crl_addrb_rom_ram_array_data)  ,// 读出数据地址
    .addrb_rom_ram_array_weight(pe_crl_addrb_rom_ram_array_weight)  ,// 读出数据地址
    .doutb_rom_ram_array_data(pe_crl_doutb_rom_ram_array_data)      ,// 读出数据
    .doutb_rom_ram_array_weight(pe_crl_doutb_rom_ram_array_weight)  ,// 读出数据
    
    .mul_mac(pe_crl_mul_mac)                             ,
    .read_mul_mac_finish(pe_crl_read_mul_mac_finish)               ,
    .result(pe_crl_result)
    );

    logic FIR_filter_clk                 ;
    logic FIR_filter_rst_n               ;
    logic FIR_filter_rst_n_crl           ;// pipeline
    logic FIR_filter_en                  ;
    logic [9:0]FIR_filter_len_of_coff    ;
    logic [3:0]FIR_filter_reduce_width_in;
    logic [3:0]FIR_filter_reduce_width_out;
    logic [9:0]FIR_filter_len_from_top   ;
    logic [9:0]FIR_filter_offset_num     ;
    logic FIR_filter_reduce_sign            ;
    logic [8:0]FIR_filter_addra_header[1:0] ;
    logic [8:0]FIR_filter_addra[1:0]        ;
    logic [13:0]FIR_filter_out_address_header      ;
    logic [13:0]FIR_filter_out_address_o           ;
    logic [9:0]FIR_filter_len_to_pe     ;
    logic FIR_filter_ready              ;
    logic [8:0]FIR_filter_ready_cnt     ; 
    logic FIR_filter_hold               ;
    logic FIR_filter_valid              ;
    logic FIR_filter_finish             ;
    
    assign FIR_filter_rst_n = rst_n;
    
    FIR_filter u_FIR_filter
    (
        .clk(FIR_filter_clk)                    ,//input
        .rst_n(FIR_filter_rst_n)                ,//input
        .rst_n_crl(FIR_filter_rst_n_crl)        ,// pipeline output
        .en(FIR_filter_en)                      ,//input
        .len_of_coff(FIR_filter_len_of_coff)    ,//input
        .reduce_width_in(FIR_filter_reduce_width_in),//input
        .reduce_width_out(FIR_filter_reduce_width_out),//output
        .offset_num(FIR_filter_offset_num),
        .len_from_top(FIR_filter_len_from_top)  ,//input
        .reduce_sign(FIR_filter_reduce_sign)    ,//output
        .addra_header(FIR_filter_addra_header)  ,//input
        .addra(FIR_filter_addra)                ,//output
        .out_address_header(FIR_filter_out_address_header) ,//input
        .out_address_o(FIR_filter_out_address_o),//output
        .len_to_pe(FIR_filter_len_to_pe)        ,//output
        .ready(FIR_filter_ready)                ,//output
        .ready_cnt(FIR_filter_ready_cnt)        ,//output
        .hold(FIR_filter_hold)                  ,//output
        .valid(FIR_filter_valid)                ,//input
        .finish(FIR_filter_finish)               //output
        );  
    
   always_comb begin
        if(average_finish_finish && FIR_filter_en)begin
            FIR_filter_clk = clk;
            pe_crl_clk_all = clk;
        end
        else begin
            FIR_filter_clk = 0  ;
            pe_crl_clk_all = 0  ;
        end
   end
    
   always_comb begin
        if(average_finish_finish && FIR_filter_en)begin
            if(mode == 'd3 || mode == 'd4 || mode == 'd5 || mode == 'd6 || mode == 'd7)begin
                if(FIR_filter_finish == 0)begin
                    pe_crl_clk[0] = clk ;
                    pe_crl_rst_n_pipeline[0] = FIR_filter_rst_n_crl;
                    pe_crl_Head_address_1[0] = FIR_filter_addra[0];
                    pe_crl_Head_address_2[0] = FIR_filter_addra[1];                    
//                    FIR_filter_valid = pe_crl_valid;
                end
                else begin
                    pe_crl_clk[0] = 0 ;
                    pe_crl_rst_n_pipeline[0] = 0    ;
                    pe_crl_Head_address_1[0] = 'd0  ;
                    pe_crl_Head_address_2[0] = 'd0  ;                          
//                    FIR_filter_valid = 0;
                end
            end
            else begin
                pe_crl_clk[0] = 0 ;
                pe_crl_rst_n_pipeline[0] = 0    ;
                pe_crl_Head_address_1[0] = 'd0  ;
                pe_crl_Head_address_2[0] = 'd0  ;                     
//                FIR_filter_valid = 0;
            end
        end
        else begin
            pe_crl_clk[0] = 0 ;
            pe_crl_rst_n_pipeline[0] = 0    ;
            pe_crl_Head_address_1[0] = 'd0  ;
            pe_crl_Head_address_2[0] = 'd0  ;                 
//            FIR_filter_valid = 0;
        end
   end
   
   always_ff @(posedge clk or negedge rst_n)begin
        if(!rst_n)begin
            FIR_filter_en <= 0  ;
            FIR_filter_len_of_coff <= 'd0   ;
            FIR_filter_len_from_top <= 'd0  ;
            FIR_filter_reduce_width_in <= 'd0;
            FIR_filter_addra_header[0] <= 'd0;
            FIR_filter_addra_header[1] <= 'd0;
            FIR_filter_valid <= 'd0 ;
            FIR_filter_out_address_header <= 'd0 ;
            FIR_filter_offset_num <= 'd0;
        end
        else if(FIR_filter_finish)begin
            FIR_filter_en <= 0  ;
        end
        else if(en)begin
            FIR_filter_valid <= pe_crl_valid;
            if(average_finish_finish && (mode == 'd3 || mode == 'd4 || mode == 'd5 || mode == 'd6 || mode == 'd7))begin
                FIR_filter_en <= 1  ;
                FIR_filter_len_of_coff <= 'd22      ;
                FIR_filter_len_from_top <= 'd488    ;
                FIR_filter_reduce_width_in <= 'd10  ;
                FIR_filter_addra_header[0] <= 'd0   ;
                FIR_filter_addra_header[1] <= 'd0   ;
                FIR_filter_out_address_header <= 'd0;
                FIR_filter_offset_num <= 'd0        ;
            end
            else if(average_finish_finish && mode == 'd2)begin
                FIR_filter_en <= 1;
                FIR_filter_len_of_coff <= 'd25      ;
                FIR_filter_len_from_top <= 'd128    ;
                FIR_filter_reduce_width_in <= 'd10  ;
                FIR_filter_addra_header[0] <= 'd0   ;
                FIR_filter_addra_header[1] <= 'd0   ;                
            end
            else if(average_finish_finish && mode == 'd1)begin
                FIR_filter_en <= 1;
                FIR_filter_len_of_coff <= 'd40      ;
                FIR_filter_len_from_top <= 'd128    ;
                FIR_filter_reduce_width_in <= 'd9   ;
                FIR_filter_addra_header[0] <= 'd0   ;
                FIR_filter_addra_header[1] <= 'd0   ;                   
            end
            else begin
                FIR_filter_en <= FIR_filter_en;
            end
        end
        else begin
            FIR_filter_en <= FIR_filter_en;
            FIR_filter_len_of_coff <= FIR_filter_len_of_coff        ;
            FIR_filter_len_from_top <= FIR_filter_len_from_top      ;
            FIR_filter_reduce_width_in <= FIR_filter_reduce_width_in;
            FIR_filter_addra_header[0] <= FIR_filter_addra_header[0];
            FIR_filter_addra_header[1] <= FIR_filter_addra_header[1];            
        end
   end     
//   logic pe_for_fir_state;
   integer i_0;
   always_ff @(posedge clk or negedge rst_n)begin
        if(!rst_n)begin
            pe_crl_en_all <= 0  ;
//            pe_for_fir_state <= 0  ;
            for(i_0 = 0; i_0 < 'd3; i_0 = i_0 + 'd1)begin
                pe_crl_en[i_0] <= 'd0;
//                pe_crl_rst_n_pipeline[i_0] <= 'd0;
                pe_crl_pe_header[i_0] <= 'd0;
                pe_crl_mode[i_0] <= 'd0 ;
                pe_crl_ready[i_0] <= 'd0;
                pe_crl_hold[i_0] <= 'd0 ;
//                pe_crl_Head_address_1[i_0] <= 'd0;
                pe_crl_Head_address_2[i_0] <= 'd0;
                pe_crl_len[i_0] <= 'd0;
                pe_crl_out_address[i_0] <= 'd0;
                pe_crl_reduce_width[i_0] <= 'd0;
                pe_crl_reduce_sign[i_0] <= 'd0;
                pe_crl_mul_mac[i_0] <= 'd0;
            end
        end
        else if(en)begin
            pe_crl_en_all <= 1  ;
            if(average_finish_finish && FIR_filter_en)begin
                pe_crl_en[0] <= 'd1 ;
//                pe_crl_rst_n_pipeline[0] <= FIR_filter_rst_n_crl;
                pe_crl_pe_header[0] <= 'd0;
                pe_crl_mode[0] <= 'd0 ;
                pe_crl_ready[0] <= FIR_filter_ready;
                pe_crl_hold[0] <= FIR_filter_hold   ;
//                pe_crl_Head_address_1[0] <= FIR_filter_addra[0];
//                pe_crl_Head_address_2[0] <= FIR_filter_addra[1];
                pe_crl_len[0] <= FIR_filter_len_to_pe           ;
                pe_crl_out_address[0] <= FIR_filter_out_address_o   ;
                pe_crl_reduce_width[0] <= FIR_filter_reduce_width_out;
                pe_crl_reduce_sign[0] <= FIR_filter_reduce_sign     ;         
            end
        end
   end
   assign finish = FIR_filter_finish; 
    
endmodule
