`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/09 23:35:12
// Design Name: 
// Module Name: average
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


module average(
    input logic clk                 ,
    input logic rst_n               ,
    input logic rst_n_crl           ,// pipeline
    input logic en                  ,
    input logic en_ctl                  ,
    input logic signed[12:0]average_time   ,
    input logic [11:0]len            ,
    
    input logic Sum_up              ,// 指示是否累加
    
    output logic [8:0]addrb_spi        ,// 读出数据地址
    input logic signed[15:0]doutb_spi   ,// 读出数据
    
    input logic [8:0]addra_header  ,
    input logic [8:0]addrb_header  ,
    
    output logic wea                ,
    output logic [8:0]addra        ,
    output logic signed[31:0]dina   ,
    output logic [8:0]addrb        ,// 读出数据地址
    input logic signed[31:0]doutb   ,// 读出数据
    
    output logic signed[15:0]min_data   ,// 
    output logic signed[15:0]max_data   ,// 
    
    input logic signed [15:0]num_1      ,
    
    output logic [11:0]average_time_cnt ,
    output logic last                   ,
    output logic finish 
    );
    

    logic [7:0]state;
    logic index     ;
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            min_data <= 'd0;
            max_data <= 'd0;
            index <= 0  ;
        end
        else if(!rst_n_crl)begin
            min_data <= 'd0;
            max_data <= 'd0;
            index <= 0  ;
        end
        else if((average_time_cnt == average_time - 'd1) && wea)begin
            if(index)begin
                max_data <= (max_data > dina) ? max_data : dina;
                min_data <= (min_data < dina) ? min_data : dina;
            end
            else begin
                index <= 1      ;
                min_data <= dina;
                max_data <= dina;
            end
        end
    end


    always_ff @(posedge clk)begin
        if(!rst_n)begin
            finish <= 0;
        end
        else if(!rst_n_crl)begin
            finish <= 0;
        end
        else if((average_time_cnt == average_time - 'd1) && last)begin
            finish <= 1;
        end
        else begin
            finish <= 0;
        end
    end

    always_ff @(posedge clk)begin
        if(!rst_n)begin
            average_time_cnt <= 'd0 ;
        end
        else if(!rst_n_crl)begin
            average_time_cnt <= 'd0 ;
        end
        else if(last)begin
            average_time_cnt <= average_time_cnt + 'd1  ;
        end
    end
    
    always_comb begin
        if(!rst_n)begin
            dina = 'd0 ;
        end
        else if(!rst_n_crl)begin
            dina = 'd0 ;
        end
        else begin
            if(state == 'd1 || state == 'd2 || state == 'd3)begin    
                if((average_time_cnt == 'd0) && (Sum_up == 0))begin
                    dina = doutb_spi;
                end
                else if((average_time_cnt == 'd0) && (Sum_up == 1))begin
                    dina = (doutb_spi + doutb * num_1);
                end
                else if(average_time_cnt < average_time - 'd1)begin
                    dina = doutb_spi + doutb   ;
                end
                else if(average_time_cnt == average_time - 'd1)begin
                    if(!Sum_up)begin
                        dina = (doutb_spi + doutb) / average_time   ;
                    end
                    else begin
                        dina = (doutb_spi + doutb) / (average_time + num_1)   ;
                    end
                end       
                else begin
                    dina = 'd0   ;
                end     
            end
            else begin
                dina = 'd0     ;
            end
        end
    end
    
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            state <= 'd0    ;
            addrb_spi <= 'd0;
            wea <= 'd0      ;
            addra <= 'd0    ;
            addrb <= 'd0    ;
            last <= 0       ;
        end
        else if(!rst_n_crl)begin
            state <= 'd0    ;
            addrb_spi <= 'd0;
            wea <= 'd0      ;
            addra <= 'd0    ;
            addrb <= 'd0    ;
            last <= 0       ;
        end
        else begin
            case(state)
            'd0:begin
                if(en && en_ctl)begin
                    addrb <= addrb_header   ;
                    addra <= addra_header   ;
                    state <= 'd1            ;
                end
            end
            'd1:begin
                addrb <= addrb + 'd1        ;
                addrb_spi <= addrb_spi + 'd1;
                wea <= 1 ;
                state <= 'd2;
            end   
            'd2:begin
                addra <= addra + 'd1;
                if((addrb - addrb_header) == len - 1)begin
                    addrb <= 'd0    ;
                    addrb_spi <= 'd0;
                    state <= 'd3    ;
                    last <= 1       ;
                end
                else begin
                    addrb <= addrb + 'd1    ; 
                    addrb_spi <= addrb_spi + 'd1;              
                end
            end         
            'd3:begin
                addra <= 'd0;
                wea <= 0    ;
                last <= 0   ;
                state <= 'd0;
            end                        
            
            endcase
        end
    end

endmodule
