`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/11/09 05:03:35
// Design Name: 
// Module Name: minmax_16bit_signed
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


module minmax_16bit_signed(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,
    input logic [11:0]len           ,
    input logic signed[15:0]min_data   ,// 读出数据
    input logic signed[15:0]max_data   ,// 读出数据    

    input logic [8:0]addra_header   ,
    input logic [8:0]addrb_header   ,

    output logic wea                ,
    output logic [8:0]addra        ,
    output logic signed[31:0]dina   ,
    output logic [8:0]addrb        ,// 读出数据地址
    input logic signed[31:0]doutb   ,// 读出数据
    
    output logic last       
    );
    
    logic signed[15:0]max_min           ;
    assign max_min = max_data - min_data;
    localparam signed bit_num = 32767   ;
    logic [7:0]state    ;
    
    always_comb begin
        if(state == 'd1 || state == 'd2 || state == 'd3)begin
            dina = doutb * bit_num / max_min;
        end
        else begin
            dina = 'd0  ;
        end
    end    
    
    
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            state <= 'd0    ;
            wea <= 0        ;
            addra <= 'd0    ;
            addrb <= 'd0    ;
            last <= 0       ;
        end
        else if(!rst_n_crl)begin
            state <= 'd0    ;
            wea <= 0        ;
            addra <= 'd0    ;
            addrb <= 'd0    ;
            last <= 0       ;        
        end
        else begin
            case(state)

            'd0:begin
                if(en)begin
                    state <= 'd1    ;
                    addra <= addra_header;
                    addrb <= addrb_header;
                end
            end 
                       
            'd1:begin
                state <= 'd2    ;
                wea <= 1        ;
                addrb <= addrb + 'd1;
            end
            
            'd2:begin
                if((addrb - addrb_header) == len - 'd1)begin
                    state <= 'd3;
                    addrb <= 'd0;
                    addra <= addra + 'd1;
                    last <= 1  ;
                end
                else begin
                    addra <= addra + 'd1;
                    addrb <= addrb + 'd1;
                end
            end   
                 
            'd3:begin
                wea <= 0        ;
                addra <= 'd0    ;
                state <= 'd0    ;
                last <= 0       ;
            end    
                       
            default: state <= 'd0;  // 默认情况
            
            endcase
        end
    end    
    
endmodule
