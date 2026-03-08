`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/11/07 02:10:24
// Design Name: 
// Module Name: sigmoid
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


module sigmoid(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,
    
    input logic [10:0]len           ,

    input logic [13:0]addra_header   ,
    input logic [13:0]addrb_header   ,
    
    output logic wea                ,
    output logic [13:0]addra         ,
    output logic signed[15:0]dina   ,
    output logic [13:0]addrb         ,
    input logic signed[15:0]doutb   ,
    
    output logic last   
    );
    
    
    logic [7:0]state    ;
    always_comb begin
        if(en)begin
            if((addra >= 'd12 && addra <= 'd30) || (addra >= 'd43 && addra <= 'd61) || (addra >= 'd76 && addra <= 'd95))begin
                if(doutb > 0)begin
                    dina = 'd1  ;
                end
                else begin
                    dina = 'd0  ;
                end
            end
            else begin
                dina = 'd0  ;
            end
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
            last <= 0  ;
        end
        else if(!rst_n_crl)begin
            state <= 'd0    ;
            wea <= 0        ;
            addra <= 'd0    ;
            addrb <= 'd0    ;
            last <= 0  ;        
        end
        else begin
            case(state)

            'd0:begin
                if(en)begin
                    addra <= addra_header    ;
                    addrb <= addrb_header    ;         
                    state <= 'd1    ;
                end       
            end
            
            'd1:begin
                state <= 'd2        ;
                wea <= 1            ;
                addrb <= addrb + 'd1;
            end
            
            'd2:begin
                if((addrb - addrb_header) == len - 'd1)begin
                    state <= 'd3    ;
                    addrb <= 'd0    ;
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
                last <= 0  ;
            end    
            
//            'd3:begin
//                state <= 'd0    ;
//            end               
            default: state <= 'd0;  // Ä¬ÈÏÇé¿ö
            
            endcase
        end
    end
    
endmodule
