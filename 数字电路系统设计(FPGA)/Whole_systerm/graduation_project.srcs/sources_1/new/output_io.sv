`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/01/05 17:00:47
// Design Name: 
// Module Name: output_io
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


module output_io(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,

    input logic [7:0] index_1_last ,
    input logic [7:0] index_2_last ,
    input logic [7:0] index_3_last ,
    
    output logic [7:0] inde_last ,
    output logic last
    );
    logic [3:0]state;
    always_ff @(posedge clk)begin
        if(!rst_n)begin    
            inde_last <= 'd0;
            state <= 'd0      ;
            last <= 'd0     ;
        end
        else if(!rst_n_crl)begin
            inde_last <= 'd0;
            state <= 'd0      ;
            last <= 'd0     ;         
        end
        else begin
            case(state)

            'd0:begin
                if(en)begin
                    state <= 'd1    ;
                    inde_last <= index_1_last;
                    last <= 1;
                end       
            end    
            'd1:begin
                state <= 'd2    ;
                inde_last <= index_2_last;
                
            end
            'd2:begin
                state <= 'd3    ;
                inde_last <= index_3_last;
            end
            'd3:begin
                state <= 'd0    ;
                last <= 0       ;
            end                     
            default: state <= 'd0;  // Ä¬ÈÏÇé¿ö
                                    
            endcase        
        end
    end
    
endmodule
