`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/05 11:45:46
// Design Name: 
// Module Name: PE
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


module PE
#(datawidth = 16,mac_num = 5)
(
//    input logic rst_n                                     ,
    input logic mode                                      ,
    input logic signed[datawidth - 1:0]data[mac_num - 1:0]    ,
    input logic signed[datawidth - 1:0]weight[mac_num - 1:0]  ,
    output logic signed[2 * datawidth - 1:0]sum
    );
    logic signed[2 * datawidth - 1:0]result[mac_num - 1:0]  ;
    genvar i;  // ÉùÃ÷ genvar ±äÁ¿
    generate
        for (i = 0; i < mac_num; i = i + 1) begin : mac_gen
            mac  
            #(.datawidth(datawidth))
            u_mac
            (
                .mode(mode)                ,
//                .rst_n(rst_n)              ,
                .a(data[i])          ,
                .b(weight[i])        ,
                .c(result[i])
            );
        end
    endgenerate  
//    integer j;
//    always_comb begin
//        sum = 'd0;
//        for(j = 0; j < mac_num; j++)begin
//            sum = result[j] + sum;
//        end
//    end
     assign sum = result[0] + result[1] + result[2] + result[3] + result[4];
endmodule
