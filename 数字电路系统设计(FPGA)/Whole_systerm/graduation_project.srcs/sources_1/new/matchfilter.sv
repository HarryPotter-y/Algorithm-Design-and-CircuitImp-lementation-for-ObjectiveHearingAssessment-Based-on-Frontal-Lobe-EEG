`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/16 15:24:22
// Design Name: 
// Module Name: matchfilter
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


module matchfilter
#(offset_num = 0)
(
    input logic clk                 ,
    input logic rst_n               ,
    output logic rst_n_crl          ,// pipeline
    input logic en                  ,
    input logic [9:0]len_of_coff    ,
    input logic [9:0]len_from_top   ,
    output logic reduce_sign        ,
    input logic  [8:0]addra_header[1:0]  ,
    output logic [8:0]addra[1:0]         ,
    output logic [9:0]len_to_pe     ,
    output logic ready              ,
    output logic [8:0]ready_cnt     , 
    output logic hold               ,
    input  logic valid              ,
    output logic finish
    );

    always_comb begin
        rst_n_crl = ~valid;
    end
    
    integer i           ;
    always_ff @(posedge clk)begin
        if(!rst_n)begin          
            for(i = 0; i < 2; i = i + 1)begin
                addra[i] <= 'd0;
            end
            len_to_pe <= offset_num;
            ready <= 'd0    ;
            ready_cnt <= 'd0;
            hold <= 'd0     ; 
            
//            last_len <= 'd0 ;
            reduce_sign <= 0    ;
        end
        else if(en)begin      
            ready <= 'd1    ;
            if(valid == 0)begin
                if(ready_cnt == 0)begin
                    addra[0] <= addra_header[0] ;
                    addra[1] <= addra_header[1] + len_of_coff - 'd1 - offset_num;
                end
                else begin
                    addra[0] <= addra[0];
                    addra[1] <= addra[1];
                end
            end
            else begin
                if(ready_cnt < len_from_top)begin
                    addra[0] <= addra[0] + 'd1  ;
                    ready_cnt <= ready_cnt + 'd1;
                    if(len_from_top - ready_cnt >= len_of_coff)begin
                        if(len_to_pe < len_of_coff)begin
                            len_to_pe <= len_to_pe + 'd1;
                            addra[1] <= addra[1] - 'd1  ;
                        end
                        else begin
                            len_to_pe <= len_to_pe  ;
                            addra[1] <= addra[1]    ;
                            hold <= 1'b1            ;
                        end                           
                    end
                    else begin
                        hold <= 1'b0;
                        len_to_pe <= len_to_pe - 'd1;
                        addra[1] <= addra[1]        ;
                        reduce_sign <= 1            ;
                    end
                end
                else begin
                    ready_cnt <= ready_cnt  ;
                    len_to_pe <= len_to_pe  ;
                    hold <= hold            ;
                    addra[1] <= addra[1]    ;
                    addra[0] <= addra[0]    ;
                end
            end
        end
        else begin
            ready_cnt <= ready_cnt  ;
            len_to_pe <= len_to_pe  ;
            hold <= hold            ;
            addra[1] <= addra[1]    ;
            addra[0] <= addra[0]    ;
        end
    end    

    always_ff @(posedge clk)begin
        if(!rst_n)begin
            finish <= 0;
        end
        else if(en)begin
            if(ready_cnt == len_from_top)begin
                finish <= 1'b1;
            end
            else begin
                finish <= finish;
            end
        end
        else begin
            finish <= finish;
        end
    end   
endmodule