`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/20 15:05:09
// Design Name: 
// Module Name: pe_crl_1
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


module pe_crl_1(
    input logic clk                    ,
    input logic en                     ,
    input logic rst_n_pipeline         ,
    input logic [6:0]pe_header         ,
    input logic ready                  ,
    output logic valid                 ,
    input logic hold                   ,
    input logic [13:0]Head_address_1   ,
    input logic [13:0]Head_address_2   ,
    input logic [12:0]len              ,
    input logic [13:0]out_address      ,
    input logic [3:0]reduce_width      ,
    
    output logic [8:0]addra_rom_ram_array              ,// 写入数据地址
    output logic [15:0]dina_rom_ram_array              ,// 写入数据
    output logic [13:0]addrb_rom_ram_array_data        ,// 读出数据地址
    output logic [13:0]addrb_rom_ram_array_weight      ,// 读出数据地址
    input logic signed[15:0]doutb_rom_ram_array_data   ,// 读出数据
    input logic signed[15:0]doutb_rom_ram_array_weight ,// 读出数据
    
    input logic mul_mac                             ,
    input logic signed[15:0]mul_mac_data            ,
    
    output logic signed[15:0]result
    );
    
    
endmodule
