`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/11/10 01:24:55
// Design Name: 
// Module Name: Find_peak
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


module Find_peak(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,
    
    input logic [11:0]len           ,

    input logic [13:0]addra_header   ,
    input logic [13:0]addrb_header   ,
    
    output logic wea                ,
    output logic [13:0]addra        ,
    output logic signed[15:0]dina   ,
    output logic [13:0]addrb        ,
    input logic signed[15:0]doutb   ,
    
    output logic [11:0]peak_len      , 
    
    output logic last   
    );
//    assign peak_len = addra[11:0];
    logic [7:0]state    ;
    logic [7:0]cnt      ;
    logic first_index   ;
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            state <= 'd0    ;
            wea <= 0        ;
            dina <= 'd0     ;
            addra <= 'd0    ;
            addrb <= 'd0    ;
            last <= 0       ;
            cnt <= 'd0      ;
            
            peak_len <= 'd0 ;
            first_index <= 0;
        end
        else if(!rst_n_crl)begin
            state <= 'd0    ;
            wea <= 0        ;
            dina <= 'd0     ;
            addra <= 'd0    ;
            addrb <= 'd0    ;
            last <= 0       ;
            cnt <= 'd0      ;
            
            peak_len <= 'd0 ;
            first_index <= 0;   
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
//                wea <= 0        ;
                if((addrb - addrb_header) < len - 'd1)begin
                    addrb <= addrb + 'd1;
                    wea <= 0        ;
                    if(doutb == 'd1)begin
                        cnt <= 'd1  ;
                        state <= 'd2;
                    end
                end
                else begin
                    last <= 'd1 ;
                    state <= 'd3;
                    if(cnt != 'd0)begin
                        dina <= addrb - 'd2 - (cnt >> 1);
                        wea <= 1    ;
                        if(first_index)begin
                            addra <= addra + 'd1;
                        end
                        else begin
                            first_index <= 1;
                        end
                    end
                    else begin
                        wea <= 0    ;
                    end
                end
            end
            
            'd2:begin
                if((addrb - addrb_header) < len - 'd1)begin
                    addrb <= addrb + 'd1;
                    if(doutb == 'd0)begin
                        cnt <= 'd0      ;
                        state <= 'd1    ;
                        if(first_index)begin
                            addra <= addra + 'd1;
                        end
                        else begin
                            first_index <= 1;
                        end
                        dina <= addrb - 'd2 - (cnt >> 1);
                        wea <= 1        ;
                    end
                    else begin
                        cnt <= cnt + 'd1  ;
                    end
                end
                else begin
                    state <= 'd3;
                    last <= 'd1 ;
                    if(cnt != 'd0)begin
                        dina <= addrb - 'd2 - (cnt >> 1);
                        wea <= 1        ;
                        addra <= addra + 'd1;
                    end
                end
            end   
                 
            'd3:begin
                state <= 'd0    ;
                wea <= 0        ;
                dina <= 'd0     ;
                addrb <= 'd0    ;
                last <= 0       ;
                cnt <= 'd0      ;
                peak_len <= addra - addra_header + 'd1;
            end    
            
            default: state <= 'd0;  // Ä¬ÈÏÇé¿ö
            
            endcase
        end
    end    
    
endmodule
