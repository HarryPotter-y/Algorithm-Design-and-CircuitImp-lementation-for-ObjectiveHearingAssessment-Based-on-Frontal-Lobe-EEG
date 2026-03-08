`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/11/10 18:50:27
// Design Name: 
// Module Name: Peak_choice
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


module Peak_choice(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,

    input logic [13:0]addrb_header  ,
    output logic [13:0]addrb        ,
    input logic signed[15:0]doutb   ,
    
    input logic [11:0]peak_len      , 
    
    output logic [7:0] index_1_last ,
    output logic [7:0] index_2_last ,
    output logic [7:0] index_3_last ,
    
    output logic last   
    );


    localparam near_5_5 = 86     ;
//    localparam near_2 = 31       ;
//    localparam near_2_5 = 39     ;
//    localparam near_4 = 62       ;
    localparam near_3_5 = 55     ;
    localparam near_1_5 = 23     ;
    
    logic [8:0]last_diff_1;
    logic [8:0]last_diff_2;
    logic [8:0]last_diff_3;
    logic [8:0]diff_1   ;
    logic [8:0]diff_2   ;
    logic [8:0]diff_3   ;
    assign diff_1 = ((doutb - near_1_5) < 0) ? -(doutb - near_1_5) : (doutb - near_1_5);
    assign diff_2 = ((doutb - near_3_5) < 0) ? -(doutb - near_3_5) : (doutb - near_3_5);
    assign diff_3 = ((doutb - near_5_5) < 0) ? -(doutb - near_5_5) : (doutb - near_5_5);
    logic [7:0]state    ;
    
    always_ff @(posedge clk)begin
        if(!rst_n)begin    
            last_diff_1 <= 'd128;
            index_1_last <= 'd0 ;
        end
        else if(!rst_n_crl)begin
            last_diff_1 <= 'd128;
            index_1_last <= 'd0 ;            
        end
        else if(state == 'd2)begin
            if(diff_1 < last_diff_1)begin
                index_1_last <= doutb;
                last_diff_1 <= diff_1;
            end
        end
    end
    
    always_ff @(posedge clk)begin
        if(!rst_n)begin    
            last_diff_2 <= 'd128;
            index_2_last <= 'd0 ;
        end
        else if(!rst_n_crl)begin
            last_diff_2 <= 'd128;
            index_2_last <= 'd0 ;            
        end
        else if(state == 'd2)begin
            if(diff_2 < last_diff_2)begin
                index_2_last <= doutb;
                last_diff_2 <= diff_2;
            end
        end
    end
    
    always_ff @(posedge clk)begin
        if(!rst_n)begin    
            last_diff_3 <= 'd128;
            index_3_last <= 'd0 ;
        end
        else if(!rst_n_crl)begin
            last_diff_3 <= 'd128;
            index_3_last <= 'd0 ;        
        end
        else if(state == 'd2)begin
            if(diff_3 < last_diff_3)begin
                index_3_last <= doutb;
                last_diff_3 <= diff_3;
            end
        end
    end    
    
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            state <= 'd0        ;
            addrb <= 'd0        ;
            last <= 0           ;
        end
        else if(!rst_n_crl)begin
            state <= 'd0        ;
            addrb <= 'd0        ;
            last <= 0           ;        
        end
        else begin
            case(state)

            'd0:begin
                if(en)begin
                    state <= 'd1    ;
                    addrb <= addrb_header;
                end       
            end
            
            'd1:begin
                state <= 'd2    ;
            end            
            
            'd2:begin
                if(addrb <= peak_len)begin
                    addrb <= addrb + 'd1;                   
                end
                else begin                  
                    last <= 'd1 ;
                    state <= 'd3;
                end
            end
            
            'd3:begin
                last <= 'd0 ;
                state <= 'd0;
            end

            default: state <= 'd0;// Ä¬ÈÏÇé¿ö
            
            endcase
        end
    end    
    
endmodule
