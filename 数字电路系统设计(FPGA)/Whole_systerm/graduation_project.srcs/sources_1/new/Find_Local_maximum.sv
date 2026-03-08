`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/12/18 14:47:55
// Design Name: 
// Module Name: Find_Local_maximum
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


module Find_Local_maximum(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,
    
    input logic [11:0]len           ,

    input logic [13:0]addra_header  ,
    input logic [13:0]addrb_header  ,
    
    output logic wea                ,
    output logic [13:0]addra        ,
    output logic [15:0]dina         ,
    output logic [13:0]addrb        ,
    input logic signed[15:0]doutb   ,
    
    output logic [11:0]peak_len      , 
    
    output logic last 
    
    );
//    assign peak_len = addra -     ;
    logic [7:0]state                ;
    logic signed[15:0]doutb_before  ;
    logic index                     ;
    logic addra_first               ;
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            state <= 'd0    ;
            wea <= 0        ;
            dina <= 'd0     ;
            addra <= 'd0    ;
            addrb <= 'd0    ;
            last <= 0       ;
            
            addra_first <= 0;
            index <= 0      ;
            doutb_before <= 'd0;
            
            peak_len <= 'd0;
        end
        else if(!rst_n_crl)begin
            state <= 'd0    ;
            wea <= 0        ;
            dina <= 'd0     ;
            addra <= 'd0    ;
            addrb <= 'd0    ;
            last <= 0       ;
            
            addra_first <= 0;
            index <= 0      ;
            doutb_before <= 'd0;
            
            peak_len <= 'd0;        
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
                addrb <= addrb + 'd1;
                state <= 'd2        ;
            end
            
            'd2:begin
                doutb_before <= doutb;
                addrb <= addrb + 'd1;
                state <= 'd3        ;            
            end

            'd3:begin
                if((addrb - addrb_header) < len - 'd1)begin
                    addrb <= addrb + 'd1    ;
                    doutb_before <= doutb   ;
                    if(doutb_before <= doutb)begin
                        index <= 1  ;
                        wea <= 0    ;
                    end
                    else begin
                        if(index)begin
                            dina <= addrb - 'd2     ;
                            wea <= 1    ;
                            index <= 0  ;
                            if(addra_first)begin
                                addra <= addra + 'd1;
                            end
                            else begin
                                addra_first <= 1;
                            end
                        end
                    end
                end
                else begin
                    last <= 'd1 ;
                    state <= 'd4;
                    if(doutb_before > doutb)begin
                        dina <= addrb - 'd2 ;
                        wea <= 1            ;
                        addra <= addra + 'd1;
                        peak_len <= addra - addra_header + 'd2;
                    end
                    else begin
                        wea <= 0        ;
                        peak_len <= addra - addra_header + 'd1;
                    end
                end
            end   
                 
            'd4:begin
                state <= 'd0    ;
                wea <= 0        ;
                dina <= 'd0     ;
                addrb <= 'd0    ;
                last <= 0       ;
            end    
            
            default: state <= 'd0;  // Ä¬ÈÏÇé¿ö
            
            endcase
        end
    end    
    
endmodule
