`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/29 10:29:20
// Design Name: 
// Module Name: tb_PE_array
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


module tb_PE_array();

parameter datawidth = 16;
parameter PE_num = 16; 
parameter mac_num = 5; 
parameter sum_num = PE_num * mac_num;

logic [PE_num - 1:0]mode   ;
logic signed[datawidth - 1:0]data[sum_num - 1:0]    ;
logic signed[datawidth - 1:0]weight[sum_num - 1:0]  ;
logic signed[2 * datawidth - 1:0]sum[PE_num - 1:0];

integer i;
initial begin
    for(i = 0; i < sum_num; i = i + 1)begin
        data[i] = i;
        weight[i] = 1;
    end
end

integer j;
initial begin
    for(j = 0; j < PE_num; j = j + 1)begin
        mode[j] = 'd0;
    end
end
 PE_array  u_PE_array
(
    .mode(mode)   ,
    .data(data)   ,
    .weight(weight)  ,
    .sum(sum)
    );

endmodule
