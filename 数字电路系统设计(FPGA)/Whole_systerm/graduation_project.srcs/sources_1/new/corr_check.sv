`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/12/05 17:01:11
// Design Name: 
// Module Name: corr_check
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


module corr_check
#(L_R = 2, numtime = 7, middle = 216, average_time_para = 200, corr_num = 3)
(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,
    input logic signed [9:0] max_index   ,
    
    output logic [7:0]average_time  ,
    output logic [4:0]level         ,
    output logic hold               ,
    output logic last               ,
    output logic finish
    );
    logic signed [9:0] diff;
    logic  [9:0] diff_abs;
    assign diff = max_index - middle;
    assign  diff_abs = (diff[4] == 1)?(~diff + 1'b1):diff;

    assign average_time = average_time_para;
    logic [2:0] corr_time_cnt   ;
    logic [4:0] average_cnt     ;
    
    logic [3:0] state  ;
    always_ff @(posedge clk)begin
        if(!(rst_n && rst_n_crl))begin
            corr_time_cnt <= 'd0;
            average_cnt <= 'd0  ;
            
            finish <= 0         ;
            hold <= 0           ;
            last <= 0           ;
            
            state <= 'd0        ;
            level <= 'd10       ;
        end
        else begin
            case(state)
            
            'd0:begin
                if(en)begin
                    if(level > 'd0)begin
                        if(average_cnt <= numtime)begin
                            if(corr_time_cnt < corr_num)begin
                                if(diff_abs <= L_R)begin
                                    corr_time_cnt <= corr_time_cnt + 'd1;
                                end
                                else begin
                                    hold <= 1   ;
                                    last <= 1   ;
                                    average_cnt <= average_cnt + 'd1  ;
                                    corr_time_cnt <= 'd0    ;
                                    state <= 'd1;
                                end
                            end
                            else begin
                                 hold <= 0  ;
                                 last <= 1  ;
                                 state <= 'd1;
                                 level <= level - 'd1;
                            end
                        end
                        else begin
                            finish <= 1;
                            state <= 'd2;
                        end
                    end
                    else begin
                        finish <= 1 ;
                        state <= 'd2;   
                        level <= 'd1;                     
                    end
                end
            end
            
            'd1:begin
                hold <= 0   ;
                last <= 0   ;            
                state <= 'd0;
            end

            'd2:begin
                finish <= 0 ;
                state <= 'd0;
            end
            
            default: state <= 'd0;  // Ä¬ÈÏÇé¿ö
            
            endcase
        end
    end    
    
endmodule
