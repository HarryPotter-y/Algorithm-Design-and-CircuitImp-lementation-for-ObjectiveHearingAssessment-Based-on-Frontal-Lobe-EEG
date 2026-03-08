`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/06 16:25:29
// Design Name: 
// Module Name: pe_crl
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


module pe_crl
#(cw_len = 69, datawidth = 16, PE_num = 16, mac_num = 5, sum_num = PE_num * mac_num, moudle_num = 3)
(
    input logic clk_all                     ,
    input logic [2:0]clk                    ,
    input logic en_all                      ,
    input logic [2:0]en                     ,
    input logic rst_n                       ,
    input logic [2:0]rst_n_pipeline         ,
    
    input logic [6:0]pe_header[2:0]         ,
    input logic [2:0]mode                   ,
    input logic [2:0]ready                  ,
    output logic [2:0]valid                 ,
    input logic [2:0]hold                   ,
    input logic [13:0]Head_address_1[2:0]   ,
    input logic [13:0]Head_address_2[2:0]   ,
    input logic [12:0]len[2:0]              ,
    input logic [13:0]out_address[2:0]      ,
    input logic [3:0]reduce_width[2:0]      ,
    input logic [2:0]reduce_sign            ,
//    output logic [3:0]pe_available          ,
    
    output logic [8:0]addra_rom_ram_array[2:0]              ,// 写入数据地址
    output logic [15:0]dina_rom_ram_array[2:0]              ,// 写入数据
    output logic [13:0]addrb_rom_ram_array_data[2:0]        ,// 读出数据地址
    output logic [13:0]addrb_rom_ram_array_weight[2:0]      ,// 读出数据地址
    input logic signed[15:0]doutb_rom_ram_array_data[2:0]   ,// 读出数据
    input logic signed[15:0]doutb_rom_ram_array_weight[2:0] ,// 读出数据
    
    input logic [2:0]mul_mac    ,
//    input logic signed[15:0]mul_mac_data[2:0] ,
    output logic [2:0]read_mul_mac_finish   ,
    output logic signed[15:0]result[2:0]
    );
    
    logic signed[datawidth - 1:0]data[sum_num - 1:0]    ;
    logic signed[datawidth - 1:0]weight[sum_num - 1:0]  ;
    logic signed[2 * datawidth - 1:0]sum[PE_num - 1:0]  ;
    logic [PE_num - 1:0]PE_array_mode    ;
    PE_array u_PE_array
    (
//        .rst_n(rst_n)  ,
        .mode(PE_array_mode)    ,
        .data(data)             ,
        .weight(weight)         ,
        .sum(sum)
    );   
    
    logic [7:0]pe_array_num[2:0];
    integer k   ;
    always_comb begin
        for(k = 0;k < 3; k = k + 1)begin
            pe_array_num[k] = len[k] / 'd5  ;
            if (len[k] % 'd5 != 0) begin
                pe_array_num[k] = pe_array_num[k] + 1;
            end
        end
    end

    logic [2:0]data_en_inver;
    always_ff @(posedge clk_all or negedge rst_n or negedge rst_n_pipeline[0])begin
        if(!(rst_n && rst_n_pipeline[0]))begin    
            data_en_inver[0] <= 0;              
        end    
        else if(data_en_inver[0] == 1)begin
            data_en_inver[0] <= 0;
        end
        else if((ready[0] == 1) && (state_1[0] == 'd3))begin
            if(len_cnt[0] == len[0])begin
                data_en_inver[0] <= 1;    
            end
        end
    end
    integer i   ;
    logic [1:0]data_en[2:0];
    
//    integer i1  ;
    logic [12:0]len_cnt[2:0];
    logic [2:0]pe_finish    ;
    logic [6:0]pe_array_num_mode_cnt   ;
    logic [1:0]state_1[2:0];
    logic signed[15:0]mul_mac_data_hold[2:0];
    // 全局逻辑  主要是数据data
    always_ff @(posedge clk_all or negedge rst_n)begin
        if(!rst_n)begin    
            for(i = 0; i < sum_num; i = i + 1)begin
                data[i] <= 'd0  ;
                weight[i] <= 'd0;
            end                
        end
        else if(en_all)begin
            if((ready[0] == 1) && (state_1[0] == 'd3))begin
                if((ready[1] == 1) && (state_1[1] == 'd3))begin
                    if((ready[2] == 1) && (state_1[2] == 'd3))begin
                        // ready 2
                        if(reduce_sign[2] == 0)begin
                            if(len_cnt[2] <= len[2])begin
                                if(len_cnt[2] != 0)begin
                                    data[len_cnt[2] - 'd1 + pe_header[2] * 'd5] <= doutb_rom_ram_array_data[2]     ;
                                    weight[len_cnt[2] - 'd1 + pe_header[2] * 'd5] <= doutb_rom_ram_array_weight[2] ;
                                end
                                else if(len_cnt[2] == 0)begin
                                    data[pe_header[2] * 'd5] <= data[pe_header[2] * 'd5]      ;
                                    weight[pe_header[2] * 'd5] <= weight[pe_header[2] * 'd5]  ;
                                end
                            end
                            else begin
                                data[len_cnt[2] - 'd1 + pe_header[2] * 'd5] <= data[len_cnt[2] - 'd1 + pe_header[2] * 'd5]      ;
                                weight[len_cnt[2] - 'd1 + pe_header[2] * 'd5] <= weight[len_cnt[2] - 'd1 + pe_header[2] * 'd5]  ;
                            end   
                        end
                        else if(reduce_sign[2] == 1)begin
                            if(len_cnt[2] <= len[2] + 1)begin
                                if(len_cnt[2] == len[2] + 1)begin
                                    data[len_cnt[2] - 'd1 + pe_header[2] * 'd5] <= 'd0    ;
                                    weight[len_cnt[2] - 'd1 + pe_header[2] * 'd5] <= 'd0  ;                                    
                                end
                                else if(len_cnt[2] != 0)begin
                                    data[len_cnt[2] - 'd1 + pe_header[2] * 'd5] <= doutb_rom_ram_array_data[2]     ;
                                    weight[len_cnt[2] - 'd1 + pe_header[2] * 'd5] <= doutb_rom_ram_array_weight[2] ;
                                end
                                else if(len_cnt[2] == 0)begin
                                    data[pe_header[2] * 'd5] <= data[pe_header[2] * 'd5]      ;
                                    weight[pe_header[2] * 'd5] <= weight[pe_header[2] * 'd5]  ;
                                end
                            end
                            else begin
                                data[len_cnt[2] - 'd1 + pe_header[2] * 'd5] <= data[len_cnt[2] - 'd1 + pe_header[2] * 'd5]      ;
                                weight[len_cnt[2] - 'd1 + pe_header[2] * 'd5] <= weight[len_cnt[2] - 'd1 + pe_header[2] * 'd5]  ;
                            end                               
                        end   
                    end
//                    else begin
//                        data[pe_header[2] * 'd5] <= data[pe_header[2] * 'd5]      ;
//                        weight[pe_header[2] * 'd5] <= weight[pe_header[2] * 'd5]  ;                        
//                    end   
                    // ready 1
                    if(reduce_sign[1] == 0)begin
                        if(len_cnt[1] <= len[1])begin
                            if(len_cnt[1] != 0)begin
                                data[len_cnt[1] - 'd1 + pe_header[1] * 'd5] <= doutb_rom_ram_array_data[1]     ;
                                weight[len_cnt[1] - 'd1 + pe_header[1] * 'd5] <= doutb_rom_ram_array_weight[1] ;
                            end
                            else if(len_cnt[1] == 0)begin
                                data[pe_header[1] * 'd5] <= data[pe_header[1] * 'd5]      ;
                                weight[pe_header[1] * 'd5] <= weight[pe_header[1] * 'd5]  ;
                            end
                        end
                        else begin
                            data[len_cnt[1] - 'd1 + pe_header[1] * 'd5] <= data[len_cnt[1] - 'd1 + pe_header[1] * 'd5]      ;
                            weight[len_cnt[1] - 'd1 + pe_header[1] * 'd5] <= weight[len_cnt[1] - 'd1 + pe_header[1] * 'd5]  ;
                        end   
                    end
                    else if(reduce_sign[1] == 1)begin
                        if(len_cnt[1] <= len[1] + 1)begin
                            if(len_cnt[1] == len[1] + 1)begin
                                data[len_cnt[1] - 'd1 + pe_header[1] * 'd5] <= 'd0    ;
                                weight[len_cnt[1] - 'd1 + pe_header[1] * 'd5] <= 'd0  ;    
                            end
                            else if(len_cnt[1] != 0)begin
                                data[len_cnt[1] - 'd1 + pe_header[1] * 'd5] <= doutb_rom_ram_array_data[1]     ;
                                weight[len_cnt[1] - 'd1 + pe_header[1] * 'd5] <= doutb_rom_ram_array_weight[1] ;
                            end
                            else if(len_cnt[1] == 0)begin
                                data[pe_header[1] * 'd5] <= data[pe_header[1] * 'd5]      ;
                                weight[pe_header[1] * 'd5] <= weight[pe_header[1] * 'd5]  ;
                            end
                        end
                        else begin
                            data[len_cnt[1] - 'd1 + pe_header[1] * 'd5] <= data[len_cnt[1] - 'd1 + pe_header[1] * 'd5]      ;
                            weight[len_cnt[1] - 'd1 + pe_header[1] * 'd5] <= weight[len_cnt[1] - 'd1 + pe_header[1] * 'd5]  ;
                        end                               
                    end 
                    else begin
                        data[len_cnt[1] - 'd1 + pe_header[1] * 'd5] <= data[len_cnt[1] - 'd1 + pe_header[1] * 'd5]      ;
                        weight[len_cnt[1] - 'd1 + pe_header[1] * 'd5] <= weight[len_cnt[1] - 'd1 + pe_header[1] * 'd5]  ;
                    end                                       
                end
//                else begin
//                    data[pe_header[1] * 'd5] <= data[pe_header[1] * 'd5]      ;
//                    weight[pe_header[1] * 'd5] <= weight[pe_header[1] * 'd5]  ;        
//                end    
                // ready 0
                if(reduce_sign[0] == 0)begin
                    if(len_cnt[0] <= len[0])begin
                        if(len_cnt[0] != 0)begin
                            if(len_cnt[0] == len[0] && data_en[0] == 'd2 && data_en_inver[0] == 1)begin
                                data[len_cnt[0] - 'd1 + pe_header[0] * 'd5] <= doutb_rom_ram_array_data[0]     ;
                                weight[len_cnt[0] - 'd1 + pe_header[0] * 'd5] <= doutb_rom_ram_array_weight[0] ;
                            end
                            else if(len_cnt[0] > 1 && data_en[0] == 'd2)begin
                                data[len_cnt[0] - 'd2 + pe_header[0] * 'd5] <= doutb_rom_ram_array_data[0]     ;
                                weight[len_cnt[0] - 'd2 + pe_header[0] * 'd5] <= doutb_rom_ram_array_weight[0] ;                            
                            end
//                            $display("This is a message with a value: %d", len_cnt[0] - 'd1 + pe_header[0] * 'd5);
                        end
//                        else if(len_cnt[0] == 0)begin
//                            data[pe_header[0] * 'd5] <= data[pe_header[0] * 'd5]      ;
//                            weight[pe_header[0] * 'd5] <= weight[pe_header[0] * 'd5]  ;
//                        end
                    end
                    else begin
                        data[len_cnt[0] - 'd1 + pe_header[0] * 'd5] <= data[len_cnt[0] - 'd1 + pe_header[0] * 'd5]      ;
                        weight[len_cnt[0] - 'd1 + pe_header[0] * 'd5] <= weight[len_cnt[0] - 'd1 + pe_header[0] * 'd5]  ;
                    end   
                end
                else if(reduce_sign[0] == 1)begin
                    if(len_cnt[0] <= len[0] + 1)begin
                        if(len_cnt[0] == len[0] + 1)begin
                            data[len_cnt[0] - 'd1 + pe_header[0] * 'd5] <= 'd0    ;
                            weight[len_cnt[0] - 'd1 + pe_header[0] * 'd5] <= 'd0  ; 
                        end
                        else if(len_cnt[0] != 0)begin
                            if(data_en[0] == 'd2)begin
                                data[len_cnt[0] - 'd1 + pe_header[0] * 'd5] <= doutb_rom_ram_array_data[0]     ;
                                weight[len_cnt[0] - 'd1 + pe_header[0] * 'd5] <= doutb_rom_ram_array_weight[0] ;
                            end
                        end
                        else if(len_cnt[0] == 0)begin
                            data[pe_header[0] * 'd5] <= data[pe_header[0] * 'd5]      ;
                            weight[pe_header[0] * 'd5] <= weight[pe_header[0] * 'd5]  ;
                        end
                    end
                    else begin
                        data[len_cnt[0] - 'd1 + pe_header[0] * 'd5] <= data[len_cnt[0] - 'd1 + pe_header[0] * 'd5]      ;
                        weight[len_cnt[0] - 'd1 + pe_header[0] * 'd5] <= weight[len_cnt[0] - 'd1 + pe_header[0] * 'd5]  ;
                    end                               
                end 
                else begin
                    data[len_cnt[0] - 'd1 + pe_header[0] * 'd5] <= data[len_cnt[0] - 'd1 + pe_header[0] * 'd5]      ;
                    weight[len_cnt[0] - 'd1 + pe_header[0] * 'd5] <= weight[len_cnt[0] - 'd1 + pe_header[0] * 'd5]  ;
                end                                 
            end
//            else begin
//                data[pe_header[0] * 'd5] <= data[pe_header[0] * 'd5]      ;
//                weight[pe_header[0] * 'd5] <= weight[pe_header[0] * 'd5]  ;       
//            end
        end
    end    
    
    // mac  mode分配
    always_ff @(posedge clk_all or negedge rst_n)begin
        if(!rst_n)begin
            PE_array_mode <= 'd0;
            pe_array_num_mode_cnt <= 'd0;     
        end
        else if(en_all)begin
            if(ready == 3'b001)begin
                if(pe_array_num_mode_cnt < pe_array_num[0])begin
                    PE_array_mode[PE_num - pe_array_num_mode_cnt] <= mode[0];
                    pe_array_num_mode_cnt <= pe_array_num_mode_cnt + 'd1;
                end
                else begin
                    pe_array_num_mode_cnt <=  pe_array_num_mode_cnt;
                    PE_array_mode <= PE_array_mode;
                end
            end
            else if(ready == 3'b011)begin
                if(pe_array_num_mode_cnt < pe_array_num[0])begin
                    PE_array_mode['d8 - pe_array_num_mode_cnt] <= mode[0];
                    pe_array_num_mode_cnt <= pe_array_num_mode_cnt + 'd1;
                end
                else if((pe_array_num_mode_cnt>= pe_array_num[0]) && (pe_array_num_mode_cnt < pe_array_num[0] + pe_array_num[1]))begin
                    PE_array_mode['d8 - pe_array_num_mode_cnt] <= mode[1];
                    pe_array_num_mode_cnt <= pe_array_num_mode_cnt + 'd1;
                end          
                else begin
                    pe_array_num_mode_cnt <=  pe_array_num_mode_cnt;
                    PE_array_mode <= PE_array_mode;
                end                       
            end            
            else if(ready == 3'b111)begin
                if(pe_array_num_mode_cnt < pe_array_num[0])begin
                    PE_array_mode['d8 - pe_array_num_mode_cnt] <= mode[0];
                    pe_array_num_mode_cnt <= pe_array_num_mode_cnt + 'd1;
                end
                else if((pe_array_num_mode_cnt>= pe_array_num[0]) && (pe_array_num_mode_cnt < pe_array_num[0] + pe_array_num[1]))begin
                    PE_array_mode['d8 - pe_array_num_mode_cnt] <= mode[1];
                    pe_array_num_mode_cnt <= pe_array_num_mode_cnt + 'd1;
                end     
                else if((pe_array_num_mode_cnt>= pe_array_num[0] + pe_array_num[1]) && (pe_array_num_mode_cnt < pe_array_num[0] + pe_array_num[1] + pe_array_num[2]))begin
                    PE_array_mode['d8 - pe_array_num_mode_cnt] <= mode[2]   ;
                    pe_array_num_mode_cnt <= pe_array_num_mode_cnt + 'd1    ;
                end        
                else begin
                    pe_array_num_mode_cnt <=  pe_array_num_mode_cnt ;
                    PE_array_mode <= PE_array_mode                  ;
                end                       
            end
        end
        else begin
            pe_array_num_mode_cnt <= pe_array_num_mode_cnt ;
            PE_array_mode <= PE_array_mode                 ;            
        end
    end        
    
    // 地址逻辑控制
    
    always_ff @(posedge clk[0] or negedge rst_n_pipeline[0] or negedge rst_n)begin
        if(!rst_n)begin          
            addrb_rom_ram_array_data[0] <= 'd0  ;  // 读出数据地址
            addrb_rom_ram_array_weight[0] <= 'd0;  // 读出数据地址
        end
        else if(!rst_n || !rst_n_pipeline[0])begin
            pe_finish[0] <= 'd0         ;
            len_cnt[0] <= 'd0           ;   
            state_1[0] <= 'd0           ;
            mul_mac_data_hold[0] <= 'd0 ;
            read_mul_mac_finish[0] <= 0 ;  
            data_en[0] <= 'd0           ; 
        end    
        else if(en[0])begin
            if(state_1[0] == 'd0)begin
                if(mul_mac[0] == 1)begin
                    state_1[0] <= 'd1;
                    addrb_rom_ram_array_data[0] <= out_address[0];
                end
                else begin
                    state_1[0] <= 'd3;
                end
            end
            else if(state_1[0] == 'd1)begin
                mul_mac_data_hold[0] <= doutb_rom_ram_array_data[0];
                state_1[0] <= 'd2;
                read_mul_mac_finish[0] <= 1;
            end
            else if(state_1[0] == 'd2)begin
                state_1[0] <= 'd3;
            end
            else if(state_1[0] == 'd3)begin
                if(ready[0] == 1)begin
                    if(reduce_sign[0] == 1)begin
                        if(len_cnt[0] < len[0] + 'd1)begin
                            if(len_cnt[0] == 'd0)begin
                                data_en[0] <= 'd1   ;
                                addrb_rom_ram_array_data[0] <= Head_address_1[0];
                                if(hold[0] == 1'b1)begin
                                    addrb_rom_ram_array_weight[0] <= addrb_rom_ram_array_weight[0];
                                end
                                else begin
                                    addrb_rom_ram_array_weight[0] <= Head_address_2[0]  ;
                                end
                            end
                            else begin
                                addrb_rom_ram_array_data[0] <= addrb_rom_ram_array_data[0] + 'd1    ;
                                if(hold[0] == 1'b1)begin
                                    addrb_rom_ram_array_weight[0] <= addrb_rom_ram_array_weight[0]  ;
                                    if(data_en[0] < 'd2)begin
                                        data_en[0] <= data_en[0] + 'd1  ;
                                    end
                                end
                                else begin                        
                                    addrb_rom_ram_array_weight[0] <= addrb_rom_ram_array_weight[0] + 'd1;
                                    if(data_en[0] < 'd2)begin
                                        data_en[0] <= data_en[0] + 'd1  ;
                                    end                                    
                                end
                            end                    
                            len_cnt[0] <= len_cnt[0] + 'd1;
                        end
                        else begin
                            if(data_en_inver[0] == 1)begin
                                pe_finish[0] <= 1       ;
                            end
                            len_cnt[0] <= len_cnt[0];
                        end
                    end
                    else begin
                        if(len_cnt[0] < len[0])begin
                            if(len_cnt[0] == 'd0)begin
                                data_en[0] <= 'd1   ;
                                addrb_rom_ram_array_data[0] <= Head_address_1[0];
                                if(hold[0] == 1'b1)begin
                                    addrb_rom_ram_array_weight[0] <= addrb_rom_ram_array_weight[0];
                                    if(data_en[0] < 'd2)begin
                                        data_en[0] <= data_en[0] + 'd1  ;
                                    end                                      
                                end
                                else begin
                                    addrb_rom_ram_array_weight[0] <= Head_address_2[0]  ;
                                    if(data_en[0] < 'd2)begin
                                        data_en[0] <= data_en[0] + 'd1  ;
                                    end                                      
                                end
                            end
                            else begin
                                addrb_rom_ram_array_data[0] <= addrb_rom_ram_array_data[0] + 'd1    ;
                                if(hold[0] == 1'b1)begin
                                    if(data_en[0] < 'd2)begin
                                        data_en[0] <= data_en[0] + 'd1  ;
                                    end                                
                                    addrb_rom_ram_array_weight[0] <= addrb_rom_ram_array_weight[0]  ;
                                end
                                else begin      
                                    if(data_en[0] < 'd2)begin
                                        data_en[0] <= data_en[0] + 'd1  ;
                                    end                                                  
                                    addrb_rom_ram_array_weight[0] <= addrb_rom_ram_array_weight[0] + 'd1;
                                end
                            end                    
                            len_cnt[0] <= len_cnt[0] + 'd1;
                        end
                        else begin
                            data_en[0] <= 'd2;
                            if(data_en_inver[0] == 1)begin
                                pe_finish[0] <= 1       ;
                            end
                            len_cnt[0] <= len_cnt[0];
                        end                    
                    end                
                end
                else begin
                    pe_finish[0] <= pe_finish[0];
                    len_cnt[0] <= len_cnt[0]    ;       
                    addrb_rom_ram_array_data[0] <= addrb_rom_ram_array_data[0]      ;  // 读出数据地址
                    addrb_rom_ram_array_weight[0] <= addrb_rom_ram_array_weight[0]  ;  // 读出数据地址                                 
                end
            end
        end
        else begin
            pe_finish[0] <= pe_finish[0];
            len_cnt[0] <= len_cnt[0]    ;
            addrb_rom_ram_array_data[0] <= addrb_rom_ram_array_data[0]      ;  // 读出数据地址
            addrb_rom_ram_array_weight[0] <= addrb_rom_ram_array_weight[0]  ;  // 读出数据地址           
        end
    end
    

    always_ff @(posedge clk[1] or negedge rst_n_pipeline[1] or negedge rst_n)begin
        if(!rst_n)begin          
            addrb_rom_ram_array_data[1] <= 'd0  ;  // 读出数据地址
            addrb_rom_ram_array_weight[1] <= 'd0;  // 读出数据地址
        end
        else if(!rst_n || !rst_n_pipeline[1])begin
            pe_finish[1] <= 'd0                 ;
            len_cnt[1] <= 'd0                   ;   
            state_1[1] <= 'd0;
            mul_mac_data_hold[1] <= 'd0;
            read_mul_mac_finish[1] <= 0;  
        end    
        else if(en[1])begin
            if(state_1[1] == 'd0)begin
                if(mul_mac[1] == 1)begin
                    state_1[1] <= 'd1;
                    addrb_rom_ram_array_data[1] <= out_address[1];
                end
                else begin
                    state_1[1] <= 'd3;
                end
            end
            else if(state_1[1] == 'd1)begin
                mul_mac_data_hold[1] <= doutb_rom_ram_array_data[1];
                state_1[1] <= 'd2;
                read_mul_mac_finish[1] <= 1;
            end
            else if(state_1[1] == 'd2)begin
                state_1[1] <= 'd3;
            end
            else if(state_1[1] == 'd3)begin
                if(ready[1] == 1)begin
                    if(reduce_sign[1] == 1)begin
                        if(len_cnt[1] < len[1] + 'd1)begin
                            if(len_cnt[1] == 'd0)begin
                                addrb_rom_ram_array_data[1] <= Head_address_1[1];
                                if(hold[1] == 1'b1)begin
                                    addrb_rom_ram_array_weight[1] <= addrb_rom_ram_array_weight[1];
                                end
                                else begin
                                    addrb_rom_ram_array_weight[1] <= Head_address_2[1]  ;
                                end
                            end
                            else begin
                                addrb_rom_ram_array_data[1] <= addrb_rom_ram_array_data[1] + 'd1    ;
                                if(hold[1] == 1'b1)begin
                                    addrb_rom_ram_array_weight[1] <= addrb_rom_ram_array_weight[1]  ;
                                end
                                else begin                        
                                    addrb_rom_ram_array_weight[1] <= addrb_rom_ram_array_weight[1] + 'd1;
                                end
                            end                    
                            len_cnt[1] <= len_cnt[1] + 'd1;
                        end
                        else begin
                            pe_finish[1] <= 1       ;
                            len_cnt[1] <= len_cnt[1];
                        end
                    end
                    else begin
                        if(len_cnt[1] < len[1])begin
                            if(len_cnt[1] == 'd0)begin
                                addrb_rom_ram_array_data[1] <= Head_address_1[1];
                                if(hold[1] == 1'b1)begin
                                    addrb_rom_ram_array_weight[1] <= addrb_rom_ram_array_weight[1];
                                end
                                else begin
                                    addrb_rom_ram_array_weight[1] <= Head_address_2[1]  ;
                                end
                            end
                            else begin
                                addrb_rom_ram_array_data[1] <= addrb_rom_ram_array_data[1] + 'd1    ;
                                if(hold[1] == 1'b1)begin
                                    addrb_rom_ram_array_weight[1] <= addrb_rom_ram_array_weight[1]  ;
                                end
                                else begin                        
                                    addrb_rom_ram_array_weight[1] <= addrb_rom_ram_array_weight[1] + 'd1;
                                end
                            end                    
                            len_cnt[1] <= len_cnt[1] + 'd1;
                        end
                        else begin
                            pe_finish[1] <= 1       ;
                            len_cnt[1] <= len_cnt[1];
                        end                    
                    end                
                end
                else begin
                    pe_finish[1] <= pe_finish[1];
                    len_cnt[1] <= len_cnt[1]    ;       
                    addrb_rom_ram_array_data[1] <= addrb_rom_ram_array_data[1]      ;  // 读出数据地址
                    addrb_rom_ram_array_weight[1] <= addrb_rom_ram_array_weight[1]  ;  // 读出数据地址                                 
                end
            end
        end
        else begin
            pe_finish[1] <= pe_finish[1];
            len_cnt[1] <= len_cnt[1]    ;
            addrb_rom_ram_array_data[1] <= addrb_rom_ram_array_data[1]      ;  // 读出数据地址
            addrb_rom_ram_array_weight[1] <= addrb_rom_ram_array_weight[1]  ;  // 读出数据地址           
        end
    end
    


    always_ff @(posedge clk[2] or negedge rst_n_pipeline[2] or negedge rst_n)begin
        if(!rst_n)begin          
            addrb_rom_ram_array_data[2] <= 'd0  ;  // 读出数据地址
            addrb_rom_ram_array_weight[2] <= 'd0;  // 读出数据地址
        end
        else if(!rst_n || !rst_n_pipeline[2])begin
            pe_finish[2] <= 'd0 ;
            len_cnt[2] <= 'd0   ;   
            state_1[2] <= 'd0   ;
            mul_mac_data_hold[2] <= 'd0;
            read_mul_mac_finish[2] <= 0;  
        end    
        else if(en[2])begin
            if(state_1[2] == 'd0)begin
                if(mul_mac[2] == 1)begin
                    state_1[2] <= 'd1;
                    addrb_rom_ram_array_data[2] <= out_address[2];
                end
                else begin
                    state_1[2] <= 'd3;
                end
            end
            else if(state_1[2] == 'd1)begin
                mul_mac_data_hold[2] <= doutb_rom_ram_array_data[2];
                state_1[2] <= 'd2;
                read_mul_mac_finish[2] <= 1;
            end
            else if(state_1[2] == 'd2)begin
                state_1[2] <= 'd3;
            end
            else if(state_1[2] == 'd3)begin
                if(ready[2] == 1)begin
                    if(reduce_sign[2] == 1)begin
                        if(len_cnt[2] < len[2] + 'd1)begin
                            if(len_cnt[2] == 'd0)begin
                                addrb_rom_ram_array_data[2] <= Head_address_1[2];
                                if(hold[2] == 1'b1)begin
                                    addrb_rom_ram_array_weight[2] <= addrb_rom_ram_array_weight[2];
                                end
                                else begin
                                    addrb_rom_ram_array_weight[2] <= Head_address_2[2]  ;
                                end
                            end
                            else begin
                                addrb_rom_ram_array_data[2] <= addrb_rom_ram_array_data[2] + 'd1    ;
                                if(hold[2] == 1'b1)begin
                                    addrb_rom_ram_array_weight[2] <= addrb_rom_ram_array_weight[2]  ;
                                end
                                else begin                        
                                    addrb_rom_ram_array_weight[2] <= addrb_rom_ram_array_weight[2] + 'd1;
                                end
                            end                    
                            len_cnt[2] <= len_cnt[2] + 'd1;
                        end
                        else begin
                            pe_finish[2] <= 1       ;
                            len_cnt[2] <= len_cnt[2];
                        end
                    end
                    else begin
                        if(len_cnt[2] < len[2])begin
                            if(len_cnt[2] == 'd0)begin
                                addrb_rom_ram_array_data[2] <= Head_address_1[2];
                                if(hold[2] == 1'b1)begin
                                    addrb_rom_ram_array_weight[2] <= addrb_rom_ram_array_weight[2];
                                end
                                else begin
                                    addrb_rom_ram_array_weight[2] <= Head_address_2[2]  ;
                                end
                            end
                            else begin
                                addrb_rom_ram_array_data[2] <= addrb_rom_ram_array_data[2] + 'd1    ;
                                if(hold[2] == 1'b1)begin
                                    addrb_rom_ram_array_weight[2] <= addrb_rom_ram_array_weight[2]  ;
                                end
                                else begin                        
                                    addrb_rom_ram_array_weight[2] <= addrb_rom_ram_array_weight[2] + 'd1;
                                end
                            end                    
                            len_cnt[2] <= len_cnt[2] + 'd1;
                        end
                        else begin
                            pe_finish[2] <= 1       ;
                            len_cnt[2] <= len_cnt[2];
                        end                    
                    end                
                end
                else begin
                    pe_finish[2] <= pe_finish[2];
                    len_cnt[2] <= len_cnt[2]    ;       
                    addrb_rom_ram_array_data[2] <= addrb_rom_ram_array_data[2]      ;  // 读出数据地址
                    addrb_rom_ram_array_weight[2] <= addrb_rom_ram_array_weight[2]  ;  // 读出数据地址                                 
                end
            end
        end
        else begin
            pe_finish[2] <= pe_finish[2];
            len_cnt[2] <= len_cnt[2]    ;
            addrb_rom_ram_array_data[2] <= addrb_rom_ram_array_data[2]      ;  // 读出数据地址
            addrb_rom_ram_array_weight[2] <= addrb_rom_ram_array_weight[2]  ;  // 读出数据地址           
        end
    end
    
    logic signed[31:0]sum_result[2:0];
    logic [12:0]pe_array_num_cnt[2:0];
    
    always @(*) begin
        // 动态位扩展
        case (reduce_width[0])
            10: result[0] = {{10{sum_result[0][31]}}, sum_result[0][5:0]}   ;
            9: result[0] = {{9{sum_result[0][31]}}, sum_result[0][6:0]}    ;
            default: result[0] = 16'b0;  // 默认情况
        endcase
    end
    
    always @(*) begin
        // 动态位扩展
        case (reduce_width[1])
            10: result[1] = {{10{sum_result[1][31]}}, sum_result[1][5:0]};
            9: result[1] = {{9{sum_result[1][31]}}, sum_result[1][6:0]};
            default: result[1] = 16'b0;  // 默认情况
        endcase
    end
    
    always @(*) begin
        // 动态位扩展
        case (reduce_width[2])
            10: result[2] = {{10{sum_result[2][31]}}, sum_result[2][5:0]}   ;
            9: result[2] = {{9{sum_result[2][31]}}, sum_result[2][6:0]}    ;
            default: result[2] = 16'b0;  // 默认情况
        endcase
    end    
    
    logic [2:0]sumvalid ;
    logic [2:0]sum_clk  ;
    integer m           ;
    always_comb begin
        for(m = 0;m < 3; m = m + 1)begin
            if(pe_finish[m] == 1)begin
                sum_clk[m] = clk[m];
            end
            else begin
                sum_clk[m] = 0  ;
            end
        end
    end
    
    always_ff @(posedge clk[0] or negedge rst_n_pipeline[0] or negedge rst_n) begin
        if(!(rst_n_pipeline[0] && rst_n))begin
                pe_array_num_cnt[0] <= 'd0  ;
                sum_result[0] <= 'd0        ;
                sumvalid[0] <= 'd0          ;
        end
        else if(pe_finish[0] == 1)begin
            if(pe_array_num_cnt[0] < pe_array_num[0])begin
                sum_result[0] <= sum_result[0] + sum[pe_array_num_cnt[0]]   ;
                pe_array_num_cnt[0] <= pe_array_num_cnt[0] + 'd1            ;
            end
            else begin
                pe_array_num_cnt[0] <= pe_array_num_cnt[0]  ;
                sum_result[0] <= sum_result[0]              ;    
                sumvalid[0] <= 'd1                             ;
            end
        end
    end

    always_ff @(posedge sum_clk[1] or negedge rst_n_pipeline[1] or negedge rst_n) begin
        if(!(rst_n_pipeline[1] && rst_n))begin
                pe_array_num_cnt[1] <= 'd0  ;
                sum_result[1] <= 'd0        ;
                sumvalid[1] <= 'd0          ;
        end
        else if(pe_finish[1] == 1)begin
            if(pe_array_num_cnt[1] < pe_array_num[1])begin
                sum_result[1] <= sum_result[1] + sum[pe_array_num_cnt[1]]   ;
                pe_array_num_cnt[1] <= pe_array_num_cnt[1] + 'd1            ;
            end
            else begin
                pe_array_num_cnt[1] <= pe_array_num_cnt[1]  ;
                sum_result[1] <= sum_result[1]              ;    
                sumvalid[1] <= 'd1                          ;
            end
        end
    end

    always_ff @(posedge sum_clk[2] or negedge rst_n_pipeline[2] or negedge rst_n) begin
        if(!(rst_n_pipeline[2] && rst_n))begin
                pe_array_num_cnt[2] <= 'd0  ;
                sum_result[2] <= 'd0        ;
                sumvalid[2] <= 'd0          ;
        end
        else if(pe_finish[2] == 1)begin
            if(pe_array_num_cnt[2] < pe_array_num[2])begin
                sum_result[2] <= sum_result[2] + sum[pe_array_num_cnt[2]]   ;
                pe_array_num_cnt[2] <= pe_array_num_cnt[2] + 'd1            ;
            end
            else begin
                pe_array_num_cnt[2] <= pe_array_num_cnt[2]  ;
                sum_result[2] <= sum_result[2]              ;
                sumvalid[2] <= 'd1                          ;
            end
        end
    end

    logic [2:0]mul_clk  ;
    integer n           ;
    always_comb begin
        for(n = 0; n < 3; n = n + 1)begin
            if(sumvalid[n] == 1)begin
                mul_clk[n] = sum_clk[n];
            end
            else begin
                mul_clk[n] = 0  ;
            end
        end
    end    
    
    logic [2:0]stage_2[2:0];
    always_ff @(posedge mul_clk[0] or negedge rst_n_pipeline[0] or negedge rst_n)begin
        if(!(rst_n_pipeline[0] && rst_n))begin        
            valid[0] <= 1'b0    ;
        end
        else if(valid[0] == 1'b1)begin
            valid[0] <= 1'b0;
        end
        else begin
            if(mul_mac[0] == 1)begin
                if(stage_2[0] == 'd0)begin
                    valid[0] <= 1'b1    ;
                end
                else begin
                    valid[0] <= valid[0]    ;
                end
            end
            else begin
                valid[0] <= 1'b1;
            end
        end        
    end    
    
    always_ff @(posedge mul_clk[1] or negedge rst_n_pipeline[1] or negedge rst_n)begin
        if(!(rst_n_pipeline[1] && rst_n))begin        
            valid[1] <= 1'b0    ;
        end
        else if(valid[1] == 1'b1)begin
            valid[1] <= 1'b0;
        end
        else begin
            if(mul_mac[1] == 1)begin
                if(stage_2[1] == 'd0)begin
                    valid[1] <= 1'b1    ;
                end
                else begin
                    valid[1] <= valid[1]    ;
                end
            end
            else begin
                valid[1] <= 1'b1;
            end
        end        
    end   
    
    always_ff @(posedge mul_clk[2] or negedge rst_n_pipeline[2] or negedge rst_n)begin
        if(!(rst_n_pipeline[2] && rst_n))begin        
            valid[2] <= 1'b0    ;
        end
        else if(valid[2] == 1'b1)begin
            valid[2] <= 1'b0;
        end
        else begin
            if(mul_mac[2] == 1)begin
                if(stage_2[2] == 'd0)begin
                    valid[2] <= 1'b1    ;
                end
                else begin
                    valid[2] <= valid[2]    ;
                end
            end
            else begin
                valid[2] <= 1'b1;
            end
        end        
    end   
            
    always_ff @(posedge mul_clk[0] or negedge rst_n_pipeline[0] or negedge rst_n)begin
        if(!rst_n)begin          
            addra_rom_ram_array[0] <= 'd0   ;// 写入数据地址
            dina_rom_ram_array[0] <= 'd0    ;// 写入数据
        end
        else if(!rst_n || !rst_n_pipeline[0])begin
            stage_2[0] <= 'd0   ;  
        end
        else begin
            addra_rom_ram_array[0] <= out_address[0];
            if(mul_mac[0] == 1)begin
                if(stage_2[0] == 'd0)begin
                    dina_rom_ram_array[0] <= sum_result[0] + mul_mac_data_hold[0];
                    stage_2[0] <= 'd1   ;
                end
                else begin
                    dina_rom_ram_array[0] <= dina_rom_ram_array[0];
                    stage_2[0] <= stage_2[0];
                end
            end
            else begin
                addra_rom_ram_array[0] <= out_address[0];
                dina_rom_ram_array[0] <= sum_result[0]  ;
            end
        end
    end

    always_ff @(posedge mul_clk[1] or negedge rst_n_pipeline[1] or negedge rst_n)begin
        if(!rst_n)begin          
            addra_rom_ram_array[1] <= 'd0   ;// 写入数据地址
            dina_rom_ram_array[1] <= 'd0    ;// 写入数据
        end
        else if(!rst_n || !rst_n_pipeline[1])begin
            stage_2[1] <= 'd0   ;  
        end
        else begin
            addra_rom_ram_array[1] <= out_address[1];
            if(mul_mac[1] == 1)begin
                if(stage_2[1] == 'd0)begin
                    dina_rom_ram_array[1] <= sum_result[1] + mul_mac_data_hold[1];
                    stage_2[1] <= 'd1   ;
                end
                else begin
                    dina_rom_ram_array[1] <= dina_rom_ram_array[1];
                    stage_2[1] <= stage_2[1];
                end
            end
            else begin
                addra_rom_ram_array[1] <= out_address[1];
                dina_rom_ram_array[1] <= sum_result[1]  ;
            end
        end
    end

    always_ff @(posedge mul_clk[2] or negedge rst_n_pipeline[2] or negedge rst_n)begin
        if(!rst_n)begin          
            addra_rom_ram_array[2] <= 'd0   ;// 写入数据地址
            dina_rom_ram_array[2] <= 'd0    ;// 写入数据
        end
        else if(!rst_n || !rst_n_pipeline[2])begin
            stage_2[2] <= 'd0   ;  
        end
        else begin
            addra_rom_ram_array[2] <= out_address[2];
            if(mul_mac[2] == 1)begin
                if(stage_2[2] == 'd0)begin
                    dina_rom_ram_array[2] <= sum_result[2] + mul_mac_data_hold[2];
                    stage_2[2] <= 'd1   ;
//                    valid[2] <= 1'b1    ;
                end
                else begin
                    dina_rom_ram_array[2] <= dina_rom_ram_array[2];
                    stage_2[2] <= stage_2[2];
//                    valid[2] <= valid[2]    ;
                end
            end
            else begin
                addra_rom_ram_array[2] <= out_address[2];
                dina_rom_ram_array[2] <= sum_result[2]  ;
//                valid[2] <= 1'b1;
            end
        end
    end

endmodule