`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/11/09 16:18:54
// Design Name: 
// Module Name: minmax_16bit_signed_tb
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


module minmax_16bit_signed_tb();

logic clk               ;
logic wea               ;
logic [8:0]addra       ;
logic signed[31:0]dina  ;
logic [8:0]addrb       ;
logic signed[31:0]doutb ;

//logic [0 : 0] wea_spi;
//logic [8 : 0] addra_spi;
//logic signed[15 : 0] dina_spi;
logic [8 : 0] addrb_spi;
logic signed[15 : 0] doutb_spi;

rom_488_test u_rom_488_test (
  .clka(clk)        ,    // input wire clka
  .addra(addrb_spi) ,   // input wire [8 : 0] addra
  .douta(doutb_spi)     // output wire [15 : 0] douta
);

average_ram u_average_ram (
  .clka(clk),    // input wire clka
  .wea(wea),      // input wire [0 : 0] wea
  .addra(addra),  // input wire [13 : 0] addra
  .dina(dina),    // input wire [31 : 0] dina
  .clkb(clk),    // input wire clkb
  .addrb(addrb),  // input wire [13 : 0] addrb
  .doutb(doutb)  // output wire [31 : 0] doutb
);

logic relu_en                  ;

logic [8:0]relu_addra_header  ;
logic [8:0]relu_addrb_header  ;
logic [11:0]relu_len           ;

//logic test_wea                ;
//logic [13:0]test_addra        ;
//logic signed[15:0]test_dina   ;

logic relu_wea                  ;
logic [8:0]relu_addra           ;
logic signed[31:0]relu_dina     ;
logic [8:0]relu_addrb           ;
logic signed[31:0]relu_doutb    ;

logic minmax_wea                ;
logic [8:0]minmax_addra         ;
logic signed[31:0]minmax_dina   ;
logic [8:0]minmax_addrb         ;
logic signed[31:0]minmax_doutb  ;

logic signed[15:0]min_data   ;// 读出数据
logic signed[15:0]max_data   ;// 读出数据    
    
    
logic relu_relu_last    ;
logic minmax_last    ;

logic rst_n             ;

logic write_finish      ;

initial begin
  rst_n      = 1 ;
  #5 rst_n   = 0 ;
  #20 rst_n   = 1;
end

always begin
    #50 clk = 0 ;
    #50 clk = 1 ;
end


assign relu_len = 'd128  ;
assign relu_addra_header = 'd0 ;
assign relu_addrb_header = 'd0 ;

logic finish    ;

always_comb begin
    if(!finish)begin
        relu_doutb = doutb;
        wea = relu_wea    ;
        addra = relu_addra;
        dina = relu_dina  ;    
        addrb = relu_addrb;        
    end
    else begin
        minmax_doutb = doutb;
        wea = minmax_wea    ;
        addra = minmax_addra;
        dina = minmax_dina  ;   
        addrb = minmax_addrb;             
    end
end
    
logic signed[12:0]average_time  ;
logic [8:0]addrb_spi           ;// 读出数据地址
logic signed[15:0]doutb_spi     ;// 读出数据    
logic [11:0]average_time_cnt    ;
assign average_time = 'd6;
average u_average(
    .clk(clk)                       ,
    .rst_n(rst_n)                   ,
    .rst_n_crl(rst_n)               ,// pipeline
    .en(relu_en)                    ,
    .average_time(average_time)     ,
    .len(relu_len)                  ,
    
    .addrb_spi(addrb_spi)           ,// 读出数据地址
    .doutb_spi(doutb_spi)           ,// 读出数据
    
    .addra_header(relu_addra_header),
    .addrb_header(relu_addrb_header),
    .wea(relu_wea)                  ,
    .addra(relu_addra)              ,
    .dina(relu_dina)                ,
    .addrb(relu_addrb)              ,
    .doutb(relu_doutb)              ,
    
    .min_data(min_data)             ,// 读出数据
    .max_data(max_data)             ,// 读出数据    
    
    .average_time_cnt(average_time_cnt),
    
    .last(relu_relu_last),
    .finish(finish)
    );

minmax_16bit_signed u_minmax_16bit_signed(
    .clk(clk)                 ,
    .rst_n(rst_n)               ,
    .rst_n_crl(rst_n)           ,// pipeline
    .en(finish)                  ,
    .len(relu_len)           ,
    .min_data(min_data)   ,// 读出数据
    .max_data(max_data)   ,// 读出数据    

    .addra_header(relu_addra_header)   ,
    .addrb_header(relu_addrb_header)   ,

    .wea(minmax_wea)                ,
    .addra(minmax_addra)            ,
    .dina(minmax_dina)              ,
    .addrb(minmax_addrb)            ,// 读出数据地址
    .doutb(minmax_doutb)            ,// 读出数据
    
    .last(minmax_last)       
    );

    
localparam signed signed_param = 'd20;
logic [2:0]cnt  ;
logic [3:0]state   ;
always_ff @(posedge clk or negedge rst_n)begin
    if(!rst_n)begin
        write_finish <= 0   ;
        cnt <= 'd0          ;
        state <= 'd0        ;
    end
    else begin
        case(state)
        'd0:begin
            write_finish <= 1   ;
            state <= 'd1        ;
        end
        'd1:begin
            if(relu_relu_last)begin
                write_finish <= 0   ;
                state <= 'd2        ;
            end
        end        
        'd2:begin
            if(cnt == 'd7)begin
                state <= 'd0  ;
                cnt <= 'd0    ;
            end
            else begin
                cnt <= cnt + 'd1;
            end
        end          
        endcase
    end
end   
    
always_ff @(posedge clk or negedge rst_n)begin
    if(!rst_n)begin
        relu_en <= 0    ;
    end
    else if(finish)begin
        relu_en <= 0    ;
    end
    else if(write_finish && (!relu_relu_last))begin
        relu_en <= 1    ;
    end
    else begin
        relu_en <= relu_en;
    end
end  

endmodule
