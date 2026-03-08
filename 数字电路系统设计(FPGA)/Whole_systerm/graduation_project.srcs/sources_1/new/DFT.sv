`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/17 21:57:41
// Design Name: 
// Module Name: DFT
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


module DFT(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,
    
    input logic [11:0]len_of_num    ,

    output logic [2:0]len_of_num_o  ,
    
    output logic write_en           ,
    output logic hold               ,
    
    input logic  [13:0]addra_header[1:0] ,
    output logic [13:0]addra[1:0]        ,
    
    output logic mode                   ,
    
    input logic last                    ,
    
    input logic signed [31:0]dft_Real   ,
    input logic signed [31:0]dft_Imaginary,
    output logic [64:0]last_dft        ,
    
    output logic finish
    );
    
    assign mode = 0 ;
    
    logic [7:0]state            ;
    
    logic [11:0]len_of_num_cnt  ;
    logic data_read_index       ;
    
//    logic [64:0]last_dft        ;
    integer i;
    
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            state <= 'd0    ;
            write_en <= 0   ;
            addra[0] <= 'd0 ;
            addra[1] <= 'd0 ;
//            out_address_o <= 'd0 ;
            finish <= 0          ;
            len_of_num_o <= 'd0  ;
            hold <= 0   ;
            len_of_num_cnt <= 'd0;
            
            data_read_index <= 0;
            
            last_dft <= 'd0 ;
        end
        else if(!rst_n_crl)begin
            state <= 'd0    ;
            write_en <= 0   ;
            addra[0] <= 'd0 ;
            addra[1] <= 'd0 ;
//            out_address_o <= 'd0 ;
            finish <= 0          ;
            len_of_num_o <= 'd0  ;
            hold <= 0   ;
            len_of_num_cnt <= 'd0;
            
            data_read_index <= 0;
            
            last_dft <= 'd0 ;        
        end
        else begin
            case(state)

            'd0:begin
                finish <= 0          ;
                if(en)begin
                    state <= 'd1    ;
                    write_en <= 1   ;
                    addra[0] <= addra_header[0] ;// 这是数据起始地址
                    addra[1] <= addra_header[1] ;// 这是参数起始地址
//                    out_address_o <= out_address_header;
                    len_of_num_o <= 'd5     ;
                    len_of_num_cnt <= 'd5   ;
                    hold <= 1   ;                    
                end
            end

            'd1:begin
                if(last && (len_of_num_cnt < 'd485))begin
                    len_of_num_cnt <= len_of_num_cnt + 'd5  ;
                    addra[0] <= addra[0] + 'd5  ;
                    addra[1] <= addra[1] + 'd5  ;
                end
                else if(last && (len_of_num_cnt == 'd485))begin
                    addra[0] <= addra[0] + 'd5  ;
                    addra[1] <= addra[1] + 'd5  ;
                    len_of_num_o <= 'd3     ;
                    hold <= 0   ;
                    len_of_num_cnt <= len_of_num_cnt + 'd3  ;
                end
                else if(last && (len_of_num_cnt > 'd485) && (len_of_num_cnt < 2 * len_of_num - 'd3))begin
                    hold <= 1   ;
                    len_of_num_cnt <= len_of_num_cnt + 'd5  ;
                    len_of_num_o <= 'd5     ;
                    if(!data_read_index)begin
                        addra[0] <= addra_header[0] ;
                        addra[1] <= addra[1] + 'd3  ;
                        data_read_index <= 1;
                    end
                    else begin
                        addra[0] <= addra[0] + 'd5;
                        addra[1] <= addra[1] + 'd5  ;
                    end
                    
                end
                else if(last && (len_of_num_cnt == 2 * len_of_num - 'd3))begin
                    hold <= 0   ;
                    len_of_num_cnt <= len_of_num_cnt + 'd3  ;
                    len_of_num_o <= 'd3     ;
                    addra[0] <= addra[0] + 'd5  ;
                    addra[1] <= addra[1] + 'd5  ;
                end
                else if(last && (len_of_num_cnt == 2 * len_of_num))begin
                    state <= 'd2    ;
                    write_en <= 0   ;                    
                end
            end
            
            'd2:begin
                last_dft <= dft_Real * dft_Real + dft_Imaginary * dft_Imaginary;
                finish <= 'd1   ;
                state <= 'd0    ;
            end
            
            default: state <= 'd0;  // 默认情况
            
            endcase
        end
    end

endmodule
