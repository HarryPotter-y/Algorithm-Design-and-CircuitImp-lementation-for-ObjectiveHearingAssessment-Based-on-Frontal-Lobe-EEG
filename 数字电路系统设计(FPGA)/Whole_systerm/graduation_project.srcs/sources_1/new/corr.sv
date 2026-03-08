`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/21 20:17:36
// Design Name: 
// Module Name: corr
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


module corr
#(offset_num = 0)
(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,
    input logic [11:0]len_of_coff   ,
    input logic [11:0]len_of_num    ,
        
    output logic [2:0]len_of_num_o  ,
    
//    input logic [3:0]reduce_width_in,
//    output logic [3:0]reduce_width_out  ,
    input logic wea                 ,
    input logic signed [31:0]corr_data    ,
    output logic signed[9:0] max_index  ,
    output logic signed[9:0] max_index_final  ,
    
    output logic write_en           ,
    output logic hold               ,
    
    input logic  [13:0]addra_header[1:0] ,
    output logic [13:0]addra[1:0]        ,
    
//    input logic [13:0]out_address_header,
//    output logic [13:0]out_address_o    ,
    
    output logic mode                   ,
    
    input logic last                    ,
    output logic finish
    );
    localparam signed len_128 = 'd127;
    assign max_index_final = (max_index - len_128) > 0 ? (max_index - len_128):(len_128 - max_index);
//    assign reduce_width_out = reduce_width_in;
    assign mode = 0 ;
    
    logic [7:0]state            ;
    logic [11:0]offset_num_cnt  ;
    logic [11:0]new_offset_num_cnt  ;
    logic index;
    logic index_2;
//    logic [11:0]len_of_num_cnt  ;

    logic signed [31:0]corr_data_max;
    logic first_index               ;
    logic signed[9:0] index_cnt     ;
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            corr_data_max <= 'd0;
            first_index <= 0    ;
            index_cnt <= 'd1    ;
            max_index <= 'd0    ;
        end
        else if(!rst_n_crl)begin
            corr_data_max <= 'd0;
            first_index <= 0    ;
            index_cnt <= 'd1    ;
            max_index <= 'd0    ;
        end
        else if(write_en && wea)begin
            if(first_index == 0)begin
                first_index <= 1    ;
                corr_data_max <= corr_data  ;
            end
            else begin
                index_cnt <= index_cnt + 'd1;
                if(corr_data > corr_data_max)begin
                    max_index <= index_cnt      ;
                    corr_data_max <= corr_data  ;
                end
            end
        end
    end    
    
    
    integer i   ;
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            state <= 'd0    ;
            write_en <= 0   ;
            addra[0] <= 'd0 ;
            addra[1] <= 'd0 ;
            
            finish <= 0 ;
            
            offset_num_cnt <= 'd0;
            
            len_of_num_o <= 'd0  ;
            
            hold <= 0   ;
//            len_of_num_cnt <= 'd0;
            new_offset_num_cnt <= 'd0;
            index <= 'd0;
            index_2 <= 0;
        end
        else if(!rst_n_crl)begin
            state <= 'd0    ;
            write_en <= 0   ;
            addra[0] <= 'd0 ;
            addra[1] <= 'd0 ;

            finish <= 0     ;
            
            offset_num_cnt <= 'd0;
            
            len_of_num_o <= 'd0  ;
            
            hold <= 0                   ;
            new_offset_num_cnt <= 'd0   ;
            index <= 'd0                ;
            index_2 <= 0                ;        
        end
        else begin
            case(state)

            'd0:begin
                if(en)begin
                    state <= 'd1    ;
                    write_en <= 1   ;
                    addra[0] <= addra_header[0] ;// 这是数据起始地址
                    addra[1] <= addra_header[1] + len_of_coff - 'd1;// 这是参数起始地址
//                    out_address_o <= out_address_header;
                    new_offset_num_cnt <= 'd1;
                    len_of_num_o <= 'd1 ;
                    hold <= 0   ;
                end
            end

            'd1:begin
                if(last && (offset_num_cnt > 'd5))begin
                    offset_num_cnt <= offset_num_cnt - 'd5  ;
                    addra[0] <= addra[0] + 'd5  ;
                    addra[1] <= addra[1] + 'd5  ;
                end
                
                if(last && (offset_num_cnt <= 'd5) && (offset_num_cnt > 'd0))begin
                    offset_num_cnt <= 'd0   ;
                    len_of_num_o <= offset_num_cnt[2:0] ;
                    addra[0] <= addra[0] + 'd5  ;
                    addra[1] <= addra[1] + 'd5  ;
                    state <= 'd2;
                    hold <= 0   ;
                end
                else if(last && (offset_num_cnt == 'd0))begin
                    state <= 'd2;
                    write_en <= 0   ;
                    hold <= 0   ;
                end
            end

            'd2:begin

                write_en <= 1   ;
                if(new_offset_num_cnt + 'd1 <= 'd5)begin
                    new_offset_num_cnt <= new_offset_num_cnt + 'd1  ;
                    offset_num_cnt <= 'd0  ;
                    hold <= 0   ;
                    addra[0] <= addra_header[0];
                    addra[1] <= addra[1] - 'd1;// 这是数据起始地址
                    len_of_num_o <= new_offset_num_cnt + 'd1;
                    state <= 'd1    ;
//                    out_address_o <= out_address_o + 'd1;
                end
                
                else if((last || (!index)) && (new_offset_num_cnt + 'd1 <= len_of_coff))begin
                    new_offset_num_cnt <= new_offset_num_cnt + 'd1  ;
                    offset_num_cnt <= new_offset_num_cnt - 'd4;
                    addra[0] <= addra_header[0];
                    addra[1] <= addra_header[1] + len_of_coff - 'd1 - new_offset_num_cnt;// 这是数据起始地址
                    len_of_num_o <= 'd5 ;
                    index <= 1;
                    state <= 'd1    ;
//                    out_address_o <= out_address_o + 'd1;       
                    hold <= 1   ;       
                end
                
                else if(last && (new_offset_num_cnt + 'd1 < 2 * len_of_coff))begin
                    addra[0] <= addra_header[0] + new_offset_num_cnt -  len_of_coff + 'd1;
                    addra[1] <= addra_header[1] ;
                    new_offset_num_cnt <= new_offset_num_cnt + 'd1;
                    
//                    out_address_o <= out_address_o + 'd1;      
                    
                    if(2 * len_of_coff - new_offset_num_cnt > 'd5)begin
                        if(2 * len_of_coff - new_offset_num_cnt > 'd6)begin
                            hold <= 1;
                            state <= 'd1    ;
                        end
                        else begin
                            hold <= 0;
                            state <= state    ;
                        end
                        len_of_num_o <= 'd5 ;
                        offset_num_cnt <= 2 * len_of_coff - new_offset_num_cnt - 'd6;
                    end
                    else begin
                        hold <= 0   ;
                        len_of_num_o <= 2 * len_of_coff - new_offset_num_cnt - 'd1;
                        offset_num_cnt <= 'd0;
                    end
                end

                else if(last)begin
                    state <= 'd3;
                    finish <= 'd1;
                end
//                end
            end
            
            'd3:begin
                finish <= 'd0   ;
                state <= 'd0    ;
                write_en <= 0   ;
            end
            
            default: state <= 'd0;  // 默认情况
            
            endcase
        end
    end

endmodule
