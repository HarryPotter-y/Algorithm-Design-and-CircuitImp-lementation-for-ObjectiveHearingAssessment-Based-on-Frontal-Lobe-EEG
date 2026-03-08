`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/07 16:29:42
// Design Name: 
// Module Name: rom_ram_array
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

// a–¥  b∂¡
module rom_ram_array(
    input logic clk[19:0]           ,
    input logic [1:0]wea            ,
    input logic [13:0]addra[1:0]     ,
    input logic signed[31:0]dina[1:0],
    input logic [13:0]addrb[19:0]   ,
    output logic signed[31:0]doutb[19:0]  
    );
    logic [13:0]ram_array_addrb[1:0];
    integer i;
    always_comb begin
        for(i = 0; i < 'd2; i = i + 1)begin
            ram_array_addrb[i] = addrb[i + 'd18];
        end
    end
    
    logic [13:0]rom_array_addrb[17:0]       ;
    logic signed[15:0]rom_array_doutb[17:0] ;
    integer j                               ;
    
    always_comb begin
        for(j = 0; j < 'd18; j = j + 1)begin
            rom_array_addrb[j] = addrb[j]       ;
            doutb[j][15:0] = rom_array_doutb[j] ;
        end
    end    

rom_array u_rom_array(
    .clk(clk[17:0])         ,
    .addrb(rom_array_addrb) ,
    .doutb(rom_array_doutb)
    );   

    
ram_array u_ram_array(
    .clk_ram(clk[19:18])      ,
    .wea(wea)               ,
    .addra(addra)           ,
    .dina(dina)             ,
    .addrb(ram_array_addrb) ,
    .doutb(doutb[19:18])     
    );    

endmodule
