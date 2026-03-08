`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/12/05 16:55:43
// Design Name: 
// Module Name: dft_check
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


module dft_check(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,
    
    input logic [64:0]last_dft      ,
//    output logic hold               ,
    
    output logic finish
    );
    
    logic [64:0]last_dft_last   ;
    logic time_index            ;
    logic [4:0] time_cnt        ;
    
    always_ff @(posedge clk)begin
        if(!(rst_n && rst_n_crl))begin
            last_dft_last <= 'd0    ;
            time_index <= 0         ;
            finish <= 0             ;
            time_cnt <= 'd0         ;
//            hold <= 0               ;
        end
        else if(en)begin
            if(!time_index)begin
                last_dft_last <= last_dft   ;
                time_index <= 1             ;
                time_cnt <= 'd1             ;
            end
            else begin
                if(time_cnt < 'd9)begin
                    if(last_dft >= last_dft_last)begin
                        finish <= 1 ;
                    end
                    else begin
                        time_cnt <= time_cnt + 'd1  ;
                        last_dft_last <= last_dft   ;
                    end
                end
                else if(time_cnt == 'd9)begin
                    finish <= 1 ;
                    if(last_dft < last_dft_last)begin
                        time_cnt <= time_cnt + 'd1  ;
                    end                    
                end
            end
        end
    end
    
endmodule
