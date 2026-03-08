`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/12/19 13:49:05
// Design Name: 
// Module Name: conv_1d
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


module conv_1d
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
//    logic [2:0]padding_cnt;
    logic index;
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

//    always_ff @(posedge clk)begin
//        if(!rst_n)begin
//            index <= 'd0 ;
//        end
//        else if(!rst_n_crl)begin
//            index <= 'd0 ;
//        end
//        else if(last && (!index))begin
//            index <= 'd1 ;
//        end
//    end  

    always_ff @(posedge clk)begin
        if(!rst_n)begin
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
            
//            padding_cnt <= 'd0;
        end
        else if(!rst_n_crl)begin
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
            
//            padding_cnt <= 'd0;        
        end
        else begin
            case(state)
            'd0:begin
                if(en)begin
                    state <= 'd1    ;
                    write_en <= 1   ;
                    addra[0] <= addra_header[0] ;// 这是数据起始地址
                    addra[1] <= addra_header[1];// 这是参数起始地址
                    
                    len_of_num_o <= 'd1     ;
                    hold <= 1   ;
                    
                    len_of_num_cnt <= 'd0   ;
                    
                    data_channel_cnt <= 'd1 ;
                end
            end

            'd1:begin
                if(last)begin
                    if(weight_channel_cnt < out_ch_num)begin
                        if(len_of_num_cnt < len_of_num)begin
                            if(data_channel_cnt < in_ch_num)begin
                                hold <= 1;
                                addra[0] <= addra_header[0] + data_channel_cnt * offset_num + len_of_num_cnt    ;
                                addra[1] <= addra_header[1] + weight_channel_cnt * in_ch_num + data_channel_cnt ;// 这是参数起始地址
                                if(data_channel_cnt == in_ch_num - 'd1)begin
                                    data_channel_cnt <= 'd0 ;
                                    len_of_num_cnt <= len_of_num_cnt + 'd1;
                                    hold <= 0   ;
                                end
                                else begin
                                    data_channel_cnt <= data_channel_cnt + 'd1  ;
                                end
                            end
                            else begin
                                data_channel_cnt <= 'd0 ;
                                len_of_num_cnt <= len_of_num_cnt + 'd1;
                                hold <= 0   ;
                            end
                        end
                        
                        else begin
                            weight_channel_cnt <= weight_channel_cnt + 'd1  ;
                            len_of_num_cnt <= 'd0;
                            hold <= 1   ;
                            data_channel_cnt <= 'd1;
                            addra[0] <= addra_header[0]    ;
                            addra[1] <= addra_header[1] + (weight_channel_cnt + 'd1) * in_ch_num + data_channel_cnt ;// 这是参数起始地址                            
                        end
                    end   
                    else begin
                        finish <= 'd1   ;
                        state <= 'd3    ;
                    end               
                end
            end
            
            'd3:begin
                finish <= 'd0   ;
                state <= 'd0    ;
                write_en <= 0   ;
            end
            
            default: state <= 'd0   ;  // 默认情况
            
            endcase
        end
    end
    
endmodule
