`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/11/07 00:27:45
// Design Name: 
// Module Name: upsample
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


module upsample(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,
    
    input logic [11:0]len           ,
    
    input logic [13:0]addra_header  ,
    input logic [13:0]addrb_header  ,
    
    output logic wea                ,
    output logic [13:0]addra         ,
    output logic signed[15:0]dina   ,
    output logic [13:0]addrb         ,
    input logic signed[15:0]doutb   ,
    
//    output logic [2:0]upsample_time ,
    output logic last   
    );
    
    logic [7:0]state    ;
    logic signed[15:0]last_data   ;
    logic index;
    logic start;
    
    assign dina = doutb ;
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            index <= 0        ;
        end
        else if(!rst_n_crl)begin
            index <= 0        ;
        end
        else if(en)begin
            index <= ~index ;
        end
        else begin
            index <= 0  ;
        end
    end

//    always_comb begin
//        if(state == 'd1 || state == 'd2)begin
//            wea = ~index   ;
//        end
//        else begin
//            wea = 0   ;
//        end
//    end
    
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            state <= 'd0    ;
            addra <= 'd0    ;
            addrb <= 'd0    ;
            last <= 0       ;
            wea <= 0        ;
        end
        else if(!rst_n_crl)begin
            state <= 'd0    ;
            addra <= 'd0    ;
            addrb <= 'd0    ;
            last <= 0       ;
            wea <= 0        ;        
        end
        else begin
            case(state)
            
            'd0:begin
                if(en)begin
                    addra <= addra_header;
                    addrb <= addrb_header;
                    state <= 'd1         ;
                end
            end

            'd1:begin
                state <= 'd2    ;
//                addrb <= addrb + 'd1;
                wea <= 1        ;
            end
            
            'd2:begin
                addra <= addra + 'd1;
                if((addrb - addrb_header) == len - 'd1)begin
                    state <= 'd3    ;
                end
                else begin
                    if(!index)begin
                        addrb <= addrb + 'd1    ;
                    end
                end
            end     
            
            'd3:begin
                if((addra - addra_header) == ((len << 1) - 'd2))begin
                    state <= 'd4    ;
                    addra <= addra + 'd1;
                    last <= 1       ;
                end
                else begin
                    addra <= addra + 'd1;
                end
            end
            
            'd4:begin
                last <= 0       ;
                wea <= 0        ;
                state <= 'd0    ;
                addra <= 'd0    ;
                addrb <= 'd0    ;                
            end     
                     
            default: state <= 'd0;  // Ä¬ÈÏÇé¿ö
            
            endcase
        end
    end    
    
endmodule
