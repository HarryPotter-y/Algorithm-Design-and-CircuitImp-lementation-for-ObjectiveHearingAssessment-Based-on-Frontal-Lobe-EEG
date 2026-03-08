`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/11/11 05:22:35
// Design Name: 
// Module Name: self_check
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


module self_check(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,
    
    input logic [7:0] index_1_last ,
    input logic [7:0] index_2_last ,
    input logic [7:0] index_3_last ,
    
    output logic last              ,
    output logic accept            ,
    input logic debug
    );
    
    localparam min_diff = 29    ;
    localparam max_diff = 34    ;
    
    localparam index_1_L = 12    ;
    localparam index_1_R = 32    ;
    localparam index_2_L = 39    ;
    localparam index_2_R = 71    ;
    localparam index_3_L = 77    ;
    localparam index_3_R = 97    ;
    
    logic [7:0]state    ;
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            last <= 0   ;
            accept <= 0 ;
        end
        else if(!rst_n_crl)begin
            last <= 0   ;
            accept <= 0 ;        
        end
        else begin
            case(state)

            'd0:begin
                if(en)begin
                    if(index_1_last >= index_1_L && index_1_last <= index_1_R && 
                    index_2_last >= index_2_L && index_2_last <= index_2_R &&
                    index_3_last >= index_3_L && index_3_last <= index_3_R )begin
                        state <= 'd1;
                    end
                    else begin
                        state <= 'd3;
                        last <= 1   ;
                    end
                end       
            end
            
            'd1:begin
                last <= 1   ;
                state <= 'd2;
                if((index_2_last - index_1_last) >= min_diff && (index_3_last - index_2_last) >= min_diff
                 && (index_3_last - index_2_last) <= max_diff && (index_2_last - index_1_last) <= max_diff)begin
                    if(debug)begin
                        accept <= 0 ;
                    end
                    else begin
                        accept <= 1 ;
                    end
                end
            end  
                       
//            'd1:begin
//                last <= 1   ;
//                state <= 'd2;
//                if((index_2_last - index_1_last) >= min_diff && (index_3_last - index_2_last) >= min_diff
//                 && (index_3_last - index_2_last) <= max_diff && (index_2_last - index_1_last) <= max_diff)begin
//                    accept <= 1 ;
//                end
//            end            
            
            'd2:begin
                last <= 0   ;
                state <= 'd0;
            end             
            
            default: state <= 'd0;  // Ä¬ÈÏÇé¿ö
            
            endcase
        end    
    end
    
    
endmodule
