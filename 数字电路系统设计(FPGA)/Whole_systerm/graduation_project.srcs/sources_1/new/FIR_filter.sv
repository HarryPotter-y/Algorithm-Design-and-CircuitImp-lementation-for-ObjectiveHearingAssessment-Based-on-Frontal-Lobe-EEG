`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/11 16:27:07
// Design Name: 
// Module Name: FIR_filter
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

// 地址0是数据，地址1是滤波器参数
module FIR_filter
(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,
    input logic [11:0]len_of_coff   ,
    input logic [11:0]len_of_num    ,
    
    input logic [11:0]offset_num    ,
    
    output logic [2:0]len_of_num_o  ,
    
    input logic [3:0]reduce_width_in,
    output logic [3:0]reduce_width_out  ,
    
    output logic write_en           ,
    output logic hold               ,
    
    input logic  [13:0]addra_header[1:0] ,
    output logic [13:0]addra[1:0]        ,
    
    input logic [13:0]out_address_header,
    output logic [13:0]out_address_o    ,
    
    output logic fir                    ,
    output logic mode                   ,
    
    input logic last                    ,
    output logic finish
    );
    assign reduce_width_out = reduce_width_in;
    assign mode = 0 ;
    
    logic [7:0]state            ;
//    logic [11:0]output_num_cnt  ;
    logic [11:0]offset_num_cnt  ;
    logic [11:0]new_offset_num_cnt  ;
    logic [11:0]len_of_num_cnt  ;
//    logic index;// 指示地址是否增加了5
    integer i;
    
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            state <= 'd0    ;
            write_en <= 0   ;
            addra[0] <= 'd0;
            addra[1] <= 'd0;
            out_address_o <= 'd0 ;
            
            finish <= 0         ;
            fir <= 0            ;
            
            offset_num_cnt <= 'd0;
            
            len_of_num_o <= 'd0  ;
            
            hold <= 0   ;
            len_of_num_cnt <= 'd0;
            new_offset_num_cnt <= 'd0;
        end
        else if(!rst_n_crl)begin
            state <= 'd0        ;
            write_en <= 0       ;
            addra[0] <= 'd0     ;
            addra[1] <= 'd0     ;
            out_address_o <= 'd0;
            
            finish <= 0         ;
            fir <= 0            ;
            
            offset_num_cnt <= 'd0;
            
            len_of_num_o <= 'd0  ;
            
            hold <= 0           ;
            len_of_num_cnt <= 'd0       ;  
            new_offset_num_cnt <= 'd0   ;        
        end
        else begin
            case(state)

            'd0:begin
                if(en)begin
                    state <= 'd1    ;
                    fir <= 1        ;
                    write_en <= 1   ;
                    addra[0] <= addra_header[0] ;// 这是数据起始地址
                    addra[1] <= addra_header[1] + len_of_coff - offset_num;// 这是参数起始地址
                    out_address_o <= out_address_header ;
                    new_offset_num_cnt <= offset_num    ;
                    if(offset_num > 'd5)begin
                        offset_num_cnt <= offset_num - 'd5  ;
                        len_of_num_o <= 'd5 ;
                        hold <= 1   ;
                    end
                    else begin
                        len_of_num_o <= offset_num[2:0] ;
                        hold <= 0   ;
                    end
                end
            end

            'd1:begin
                if(last && (offset_num_cnt > 'd5))begin
                    offset_num_cnt <= offset_num_cnt - 'd5  ;
                    addra[0] <= addra[0] + 'd5  ;
                    addra[1] <= addra[1] + 'd5  ;
                end
                else if(last && (offset_num_cnt <= 'd5) && (offset_num_cnt > 'd0))begin
                    offset_num_cnt <= 'd0   ;
                    len_of_num_o <= offset_num_cnt[2:0] ;
                    addra[0] <= addra[0] + 'd5  ;
                    addra[1] <= addra[1] + 'd5  ;
                    hold <= 0   ;
                    state <= 'd2;
                    len_of_num_cnt <= len_of_num_cnt + 'd1  ;
                end
                else if(last && (offset_num_cnt == 'd0))begin
                    hold <= 0   ;
                    state <= 'd2;
                    len_of_num_cnt <= len_of_num_cnt + 'd1  ;                    
                end
            end

            'd2:begin
                if(last)begin
                    hold <= 1   ;
                    if(len_of_num_cnt + offset_num <= len_of_coff)begin
                        state <= 'd1    ;
                        out_address_o <= out_address_o + 'd1;
                        addra[0] <= addra_header[0];
                        len_of_num_o <= 'd5 ;
                        if(new_offset_num_cnt + 'd1 < len_of_coff)begin
                            new_offset_num_cnt <= new_offset_num_cnt + 'd1  ;
                            offset_num_cnt <= new_offset_num_cnt + 'd1 - 'd5;
                            addra[1] <= addra_header[1] + len_of_coff - new_offset_num_cnt - 'd1;// 这是数据起始地址
                        end
                        else begin
                            addra[1] <= addra_header[1] ;
                            new_offset_num_cnt <= len_of_coff   ;
                            offset_num_cnt <= len_of_coff - 'd5 ;
                        end                    
                    end
                    else if(len_of_num_cnt <= len_of_num - offset_num)begin
                        state <= 'd1    ;
                        out_address_o <= out_address_o + 'd1;
                        addra[0] <= addra_header[0] + len_of_num_cnt - len_of_coff + offset_num;// 这是数据起始地址
                        len_of_num_o <= 'd5 ;
                        if(new_offset_num_cnt + 'd1 < len_of_coff)begin
                            new_offset_num_cnt <= new_offset_num_cnt + 'd1  ;
                            offset_num_cnt <= new_offset_num_cnt + 'd1 - 'd5;
                            addra[1] <= addra_header[1] + len_of_coff - new_offset_num_cnt - 'd1;// 这是数据起始地址
                        end
                        else begin
                            addra[1] <= addra_header[1] ;
                            new_offset_num_cnt <= len_of_coff   ;
                            offset_num_cnt <= len_of_coff - 'd5 ;
                        end
                    end
                    else if(len_of_num_cnt < len_of_num)begin
                        state <= 'd1;
                        if(len_of_num - len_of_num_cnt + (len_of_coff - offset_num) > 'd5)begin
                            len_of_num_o <= 'd5;
                            offset_num_cnt <= len_of_num - len_of_num_cnt + (len_of_coff - offset_num) - 'd5;
                        end
                        else if(len_of_num - len_of_num_cnt + (len_of_coff - offset_num) <= 'd5)begin
                            offset_num_cnt <= 'd0   ;
                            len_of_num_o <= len_of_num - len_of_num_cnt + (len_of_coff - offset_num);
                        end                        
                        out_address_o <= out_address_o + 'd1;
                        addra[0] <= addra_header[0] + len_of_num_cnt - len_of_coff + offset_num;// 这是数据起始地址       
                        addra[1] <= addra_header[1] ;
                    end

                    else begin
                        state <= 'd3;
                        finish <= 'd1;
                    end
                end
            end
            
            'd3:begin
                finish <= 'd0       ;
                state <= 'd0        ;
                write_en <= 0       ;
                addra[0] <= 'd0     ;
                addra[1] <= 'd0     ;
                
                out_address_o <= 'd0 ;
                
                finish <= 0         ;
                fir <= 0            ;
                
                offset_num_cnt <= 'd0;
                
                len_of_num_o <= 'd0  ;
                
                hold <= 0   ;
                len_of_num_cnt <= 'd0;
                new_offset_num_cnt <= 'd0;                
            end
            
            default: state <= 'd0;  // 默认情况
            
            endcase
        end
    end

endmodule
