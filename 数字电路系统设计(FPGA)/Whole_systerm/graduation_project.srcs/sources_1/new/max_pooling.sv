`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/11/07 02:09:56
// Design Name: 
// Module Name: max_pooling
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


module max_pooling(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,
    
    input logic [13:0]addra_header   ,
    input logic [13:0]addrb_header   ,
    input logic [10:0]len            ,
    
    output logic wea                 ,
    output logic [13:0]addra         ,
    output logic signed[15:0]dina    ,
    output logic [13:0]addrb         ,
    input logic signed[15:0]doutb    ,
    
    output logic last   
    );
    
    logic [7:0]state    ;
    logic signed[15:0]last_data   ;
    logic index;
    logic start;
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            index <= 0        ;
        end
        else if(!rst_n_crl)begin
            index <= 0        ;
        end
        else if(state == 'd2 || start)begin
            index <= ~index ;
        end
        else begin
            index <= 0  ;
        end
    end
    
    
    always_comb begin
        if(start)begin
            wea = ~index   ;
        end
        else begin
            wea = 0   ;
        end
    end
        
        
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            last_data <= 'd0;
            addra <= 'd0    ;
            dina <= 'd0     ;
            start <= 0      ;
        end
        else if(!rst_n_crl)begin
            last_data <= 'd0;
            addra <= 'd0    ;
            dina <= 'd0     ;
            start <= 0      ;        
        end
        else if(en)begin
            if(state == 'd2 || state == 'd3)begin
                last_data <= doutb  ;
                if(index)begin
                    dina <= (last_data > doutb) ? last_data : doutb;
                    start <= 1      ;
                    if(start)begin
                        addra <= addra + 'd1;
                    end
                    else begin
                        addra <= addra_header;
                    end
                end
            end
            else begin
                last_data <= 'd0;
                addra <= 'd0    ;
                dina <= 'd0     ;
                start <= 0      ;                
            end
        end
    end

    
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            state <= 'd0    ;
            addrb <= 'd0    ;
            last <= 0       ;
        end
        else if(!rst_n_crl)begin
            state <= 'd0    ;
            addrb <= 'd0    ;
            last <= 0       ;        
        end
        else begin
            case(state)
            'd0:begin
                if(en)begin
                    addrb <= addrb_header;
                    state <= 'd1    ;
                end
            end

            'd1:begin
                state <= 'd2    ;
                addrb <= addrb + 'd1;
            end
            
            'd2:begin
                if((addrb - addrb_header) == len - 'd1)begin
                    state <= 'd3    ;
                    addrb <= 'd0    ;
                end
                else begin
                    addrb <= addrb + 'd1;
                end
            end     
            
            'd3:begin
                if((addra - addra_header) == ((len >> 1) - 'd2) && index)begin
                    last <= 1       ;
                    state <= 'd4    ;
                end
            end
            
            'd4:begin
                last <= 0       ;
                state <= 'd0    ;
            end            
            
            default: state <= 'd0;  // Ä¬ÈÏÇé¿ö
            
            endcase
        end
    end    
    
endmodule
