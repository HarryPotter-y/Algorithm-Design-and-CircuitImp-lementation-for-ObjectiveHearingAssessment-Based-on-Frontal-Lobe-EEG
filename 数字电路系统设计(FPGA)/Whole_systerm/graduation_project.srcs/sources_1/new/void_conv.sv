`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/11/28 21:17:32
// Design Name: 
// Module Name: conv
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


module void_conv

(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,
    
    input logic wea                 ,
    
    input logic [11:0]len_of_coff   ,
    input logic [11:0]len_of_num    ,
    input logic [5:0] in_ch_num     ,
    input logic [5:0] out_ch_num    ,
    output logic [2:0]len_of_num_o  ,
    input logic [7:0] offset_num    ,// 其实就是数据长度128 64 32
    
    input logic [3:0]reduce_width_in,
    output logic [3:0]reduce_width_out  ,
    
    output logic write_en           ,
    output logic hold               ,
    
    input logic  [13:0]addra_header[1:0] ,
    output logic [13:0]addra[1:0]        ,
    
    input logic [13:0]out_address_header,
    output logic [13:0]out_address_o    ,
    
    output logic mode                   ,
    
    input logic last                    ,
    output logic finish
    )   ;
    
    assign reduce_width_out = reduce_width_in;
    assign mode = 0 ;
    
    logic [7:0]state            ;
    logic [11:0]data_channel_cnt ;
    logic [11:0]weight_channel_cnt ;
    logic [11:0]len_of_num_cnt  ;
    logic [2:0]padding_cnt;
    
    integer i;
    
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            out_address_o <= 'd0 ;
        end
        else if(!rst_n_crl)begin
            out_address_o <= 'd0 ;
        end
        else if(finish)begin
            out_address_o <= 'd0 ;
        end
        else if((state == 'd0) && en)begin
            out_address_o <= out_address_header ;
        end
        else if(wea)begin
            out_address_o <= out_address_o + 'd1 ;
        end
    end    

    always_ff @(posedge clk)begin
        if(!rst_n)begin
            state <= 'd0        ;
            write_en <= 0       ;
            addra[0] <= 'd0     ;
            addra[1] <= 'd0     ;
            finish <= 0         ;
            len_of_num_o <= 'd0 ;
            hold <= 0           ;
            
            data_channel_cnt <= 'd0     ;
            weight_channel_cnt <= 'd0   ;
            len_of_num_cnt <= 'd0       ;
            
            padding_cnt <= 'd0          ;
        end
        else if(!rst_n_crl)begin
            state <= 'd0        ;
            write_en <= 0       ;
            addra[0] <= 'd0     ;
            addra[1] <= 'd0     ;
            finish <= 0         ;
            len_of_num_o <= 'd0 ;
            hold <= 0           ;
            
            data_channel_cnt <= 'd0     ;
            weight_channel_cnt <= 'd0   ;
            len_of_num_cnt <= 'd0       ;
            
            padding_cnt <= 'd0          ;        
        end
        else begin
            case(state)

            'd0:begin
                if(en)begin
                    state <= 'd1    ;
                    write_en <= 1   ;
                    addra[0] <= addra_header[0] ;// 这是数据起始地址
                    addra[1] <= addra_header[1] + 'd2;// 这是参数起始地址
                    
                    len_of_num_o <= 'd3 ;
                    hold <= 1   ;
                    
                    len_of_num_cnt <= 'd1;
                    padding_cnt <= 'd1;
                    
                    data_channel_cnt <= 'd1; 
                end
            end

            'd1:begin
                if(last)begin
                    if(weight_channel_cnt < out_ch_num)begin
                        if(len_of_num_cnt <= len_of_num + 'd1)begin
                            
                            case(padding_cnt)
                            'd1:begin
                                addra[0] <= addra_header[0] + data_channel_cnt * offset_num;
                                addra[1] <= addra_header[1] + 'd2 + weight_channel_cnt * in_ch_num * 'd5 + data_channel_cnt * 'd5;// 这是参数起始地址
                                len_of_num_o <= 'd3     ;
                                
                                if(data_channel_cnt < in_ch_num - 'd1)begin
                                    data_channel_cnt <= data_channel_cnt + 'd1 ;
                                    hold <= 1   ;
                                end
                                else begin
                                    data_channel_cnt <= 'd0 ;
                                    padding_cnt <= 'd2      ;
                                    len_of_num_cnt <= len_of_num_cnt + 'd1;
                                    hold <= 0   ;
                                end
                            end
                            
                            'd2:begin
                                addra[0] <= addra_header[0] + data_channel_cnt * offset_num + 'd1;
                                addra[1] <= addra_header[1] + 'd2 + weight_channel_cnt * in_ch_num * 'd5 + data_channel_cnt * 'd5;// 这是参数起始地址
                                len_of_num_o <= 'd3 ;
                                
                                if(data_channel_cnt < in_ch_num - 'd1)begin
                                    data_channel_cnt <= data_channel_cnt + 'd1 ;
                                    hold <= 1   ;
                                end
                                else begin
                                    data_channel_cnt <= 'd0 ;
                                    padding_cnt <= 'd3      ;
                                    len_of_num_cnt <= len_of_num_cnt + 'd1;
                                    hold <= 0   ;
                                end
                            end                          

                            'd3:begin
                                addra[0] <= addra_header[0] + data_channel_cnt * offset_num;
                                addra[1] <= addra_header[1] + 'd1 + weight_channel_cnt * in_ch_num * 'd5 + data_channel_cnt * 'd5;// 这是参数起始地址
                                len_of_num_o <= 'd4 ;
                                
                                if(data_channel_cnt < in_ch_num - 'd1)begin
                                    data_channel_cnt <= data_channel_cnt + 'd1 ;
                                    hold <= 1   ;
                                end
                                else begin
                                    data_channel_cnt <= 'd0 ;
                                    padding_cnt <= 'd4      ;
                                    len_of_num_cnt <= len_of_num_cnt + 'd1;
                                    hold <= 0   ;
                                end
                            end
                            
                            'd4:begin
                                addra[0] <= addra_header[0] + data_channel_cnt * offset_num + 'd1;
                                addra[1] <= addra_header[1] + 'd1 + weight_channel_cnt * in_ch_num * 'd5 + data_channel_cnt * 'd5;// 这是参数起始地址
                                len_of_num_o <= 'd4 ;
                                
                                if(data_channel_cnt < in_ch_num - 'd1)begin
                                    data_channel_cnt <= data_channel_cnt + 'd1 ;
                                    hold <= 1   ;
                                end
                                else begin
                                    data_channel_cnt <= 'd0 ;
                                    padding_cnt <= 'd5      ;
                                    len_of_num_cnt <= len_of_num_cnt + 'd1  ;
                                    hold <= 0   ;
                                end
                            end                            
                            
                            'd5:begin
                                if(len_of_num_cnt <= len_of_num - 'd4)begin
                                    addra[0] <= addra_header[0] + data_channel_cnt * offset_num + len_of_num_cnt - 'd5;
                                    addra[1] <= addra_header[1] + weight_channel_cnt * in_ch_num * 'd5 + data_channel_cnt * 'd5;// 这是参数起始地址
                                    len_of_num_o <= 'd5 ;
                                    
                                    if(data_channel_cnt < in_ch_num - 'd1)begin
                                        data_channel_cnt <= data_channel_cnt + 'd1 ;
                                        hold <= 1   ;
                                    end
                                    else begin
                                        data_channel_cnt <= 'd0 ;
                                        len_of_num_cnt <= len_of_num_cnt + 'd1;
                                        hold <= 0   ;
                                    end   
                                end      
                                else if((len_of_num_cnt == len_of_num - 'd3) || (len_of_num_cnt == len_of_num - 'd2))begin
                                    addra[0] <= addra_header[0] + data_channel_cnt * offset_num + len_of_num_cnt - 'd5;
                                    addra[1] <= addra_header[1] + weight_channel_cnt * in_ch_num * 'd5 + data_channel_cnt * 'd5  ;// 这是参数起始地址
                                    len_of_num_o <= 'd4 ;
                                    
                                    if(data_channel_cnt < in_ch_num - 'd1)begin
                                        data_channel_cnt <= data_channel_cnt + 'd1 ;
                                        hold <= 1   ;
                                    end
                                    else begin
                                        data_channel_cnt <= 'd0 ;
                                        len_of_num_cnt <= len_of_num_cnt + 'd1  ;
                                        hold <= 0   ;
                                    end
                                end
                                else if(len_of_num_cnt == len_of_num - 'd1)begin
                                    addra[0] <= addra_header[0] + data_channel_cnt * offset_num + len_of_num_cnt - 'd5;
                                    addra[1] <= addra_header[1] + weight_channel_cnt * in_ch_num * 'd5 + data_channel_cnt * 'd5  ;// 这是参数起始地址
                                    len_of_num_o <= 'd3 ;
                                    
                                    if(data_channel_cnt < in_ch_num - 'd1)begin
                                        data_channel_cnt <= data_channel_cnt + 'd1 ;
                                        hold <= 1   ;
                                    end
                                    else begin
                                        data_channel_cnt <= 'd0 ;
                                        len_of_num_cnt <= len_of_num_cnt + 'd1  ;
                                        hold <= 0   ;
                                    end
                                end
                                else if(len_of_num_cnt == len_of_num)begin
                                    addra[0] <= addra_header[0] + data_channel_cnt * offset_num + len_of_num_cnt - 'd5;
                                    addra[1] <= addra_header[1] + weight_channel_cnt * in_ch_num * 'd5 + data_channel_cnt * 'd5  ;// 这是参数起始地址
                                    len_of_num_o <= 'd3 ;
                                    
                                    if(data_channel_cnt < in_ch_num - 'd1)begin
                                        data_channel_cnt <= data_channel_cnt + 'd1 ;
                                        hold <= 1   ;
                                    end
                                    else begin
                                        data_channel_cnt <= 'd0 ;
                                        len_of_num_cnt <= 'd1   ;
                                        hold <= 0   ;
                                        padding_cnt <= 'd1  ;
                                        weight_channel_cnt <= weight_channel_cnt + 'd1  ;
                                    end                                
                                end
                            end

                            default: padding_cnt <= 'd0;  // 默认情况
                                                                      
                            endcase
                        end
                        
                        else begin
                            weight_channel_cnt <= weight_channel_cnt + 'd1  ;
                            hold <= 1   ;
                        end
                    end   
                    else begin
                        finish <= 'd1   ;
                        state <= 'd3    ;
                    end               
                end
            end
            
            'd3:begin
                state <= 'd0    ;
                write_en <= 0   ;
                for(i = 0; i < 2; i = i + 1)begin
                    addra[i] <= 'd0;
                end
                finish <= 0          ;
                len_of_num_o <= 'd0  ;
                hold <= 0   ;
                
                data_channel_cnt <= 'd0;
                weight_channel_cnt <= 'd0;
                len_of_num_cnt <= 'd0;
                
                padding_cnt <= 'd0;
            end
            
            default: state <= 'd0;  // 默认情况
            
            endcase
        end
    end

endmodule
