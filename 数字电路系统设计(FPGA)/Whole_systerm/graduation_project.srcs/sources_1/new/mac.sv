`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/07/31 17:18:06
// Design Name: 
// Module Name: mac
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


module mac
#(datawidth = 16)
(
    input logic mode                ,
//    input logic rst_n               ,
    input logic signed[datawidth - 1:0] a ,
    input logic signed[datawidth - 1:0] b ,
    output logic signed[31:0]c
    );
    
    always_comb begin
        if(mode == 1'b1)begin
            if(a == 'd0 || b == 'd0)begin
                c = 'd0;
            end
            else begin
                c = a * b;
            end
        end
        else begin
                c = a * b;
        end
    end

endmodule
