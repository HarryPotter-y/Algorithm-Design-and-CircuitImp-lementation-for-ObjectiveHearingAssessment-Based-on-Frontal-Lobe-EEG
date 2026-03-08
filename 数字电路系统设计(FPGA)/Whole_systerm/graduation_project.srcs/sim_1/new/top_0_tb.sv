`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/03/22 21:37:42
// Design Name: 
// Module Name: top_0_tb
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


module top_0_tb();

     logic clk         ;
     // 初始化时钟信号
    initial begin
        clk = 0;  // 初始时钟为低电平
    end

    // 生成10 MHz时钟信号
    always #5 clk = ~clk;  // 每5 ns翻转一次时钟信号
    
     logic clk_200     ;
     
    // 初始化时钟信号
    initial begin
        clk_200 = 0;  // 初始时钟为低电平
    end

    // 生成10 MHz时钟信号
    always #10 clk_200 = ~clk_200;  // 每5 ns翻转一次时钟信号     
     logic reset_n     ;
     initial begin
          reset_n      = 1 ;
          #5 reset_n   = 0 ;
          #20 reset_n   = 1;
     end
     
     logic [3:0]mode   ;// 1 ABR一三五波检测; 2 ABR阈值检测; 3 38HZ; 4 40HZ; 5 42HZ;
    
     logic en          ;
     logic fir_en      ;
     logic minmax_en   ;

     logic average_en_ctl ;
     logic debug;
     initial begin
          mode = 'd2    ;
          fir_en = 0    ;
          minmax_en = 0 ;
          average_en_ctl = 1;
          debug = 0     ;
          en   = 1      ;
          #200 en   = 0 ;
     end         
    logic signed[15:0]average_doutb_spi ;// 读出数据
    
    
    // AERP
     logic [5:0]db_level  ;
     logic AERP_FINISH;
    // ASSR
     logic [4:0]db_level_ASSR ;
     logic ASSR_FINISH        ;
    // ABR
     logic [7:0] Peak_choice_index_1_last ;
     logic [7:0] Peak_choice_index_2_last ;
     logic [7:0] Peak_choice_index_3_last ;
     logic ABR_FINISH         ;
    
     logic [8:0]average_addrb_spi ;// 读出数据地址
    
     logic average_finish         ;
     logic average_last           ;
    
    // just for debug
     logic ASSR_first_finish;
     logic AERP_first_finish;
     logic [4:0]corr_average_time;
    
    
     logic [64:0]DFT_last_dft     ;
     logic [64:0]DFT_last_dft_1   ;
     logic [64:0]DFT_last_dft_2;
     logic [7:0]average_finish_cnt;
// aerp测试数据
logic [8 : 0] rom_488_test_addra;
logic signed [15 : 0]  rom_488_test_douta;
rom_488_test u_rom_488_test (
  .clka(clk),    // input wire clka
  .addra(rom_488_test_addra),  // input wire [8 : 0] addra
  .douta(rom_488_test_douta)  // output wire [15 : 0] douta
); 
logic [6 : 0] U_NET_DATA_addra;
logic signed[15 : 0] U_NET_DATA_douta;
U_NET_DATA u_U_NET_DATA (
  .clka(clk),    // input wire clka
  .addra(U_NET_DATA_addra),  // input wire [6 : 0] addra
  .douta(U_NET_DATA_douta)  // output wire [15 : 0] douta
);
always_comb begin
    if(mode == 'd1)begin
        U_NET_DATA_addra = average_addrb_spi;
    end
    else begin
        U_NET_DATA_addra = 'd0;
    end

end

always_comb begin
    if(mode == 'd2)begin
        if(average_finish_cnt % 3 == 'd0)begin
            if(corr_average_time > 0)begin
                rom_488_test_addra = average_addrb_spi + 'd0;
            end
            else begin
                rom_488_test_addra = average_addrb_spi + 'd3;
            end
        end
        else if(average_finish_cnt % 3 == 'd1)begin
            rom_488_test_addra = average_addrb_spi + 'd0;
        end
        else if(average_finish_cnt % 3 == 'd2)begin
            rom_488_test_addra = average_addrb_spi + 'd1;
        end    
        else begin
            rom_488_test_addra = average_addrb_spi;
        end
    end
    else if(mode == 'd3 || mode == 'd4 || mode == 'd5)begin
        rom_488_test_addra = average_addrb_spi    ;
    end
    else begin
        rom_488_test_addra = 'd0    ;
    end
end
logic signed[12:0]average_average_time_ASSR     ;
logic signed[12:0]average_average_time_ABR      ;
logic signed[12:0]average_average_time_AERP_1   ;
logic signed[12:0]average_average_time_AERP_2   ;
initial begin
    average_average_time_ASSR = 'd3 ;
    average_average_time_ABR = 'd3  ;
    average_average_time_AERP_1 = 'd3;
    average_average_time_AERP_2 = 'd3;
end

always_comb begin
    if(mode == 'd2)begin
        average_doutb_spi = rom_488_test_douta;
    end
    else if(mode == 'd3 || mode == 'd4 || mode == 'd5)begin
        average_doutb_spi = rom_488_test_douta;
    end
    else if(mode == 'd1)begin
        average_doutb_spi = U_NET_DATA_douta;
    end
    else begin
        average_doutb_spi = 'd0    ;
    end
end

//assign average_doutb_spi = rom_488_test_douta;

always_ff @(posedge clk or negedge reset_n)begin
    if(!reset_n)begin
        average_finish_cnt <= 'd0;
    end
    else begin
        if(average_finish)begin
            average_finish_cnt <= average_finish_cnt + 'd1;
        end
    end
end

logic [4:0]corr_average_time_in ;
logic [7:0] corr_max_index_final_in   ;
logic AERP_first_finish_next;
initial begin
    corr_average_time_in = 'd6;
    corr_max_index_final_in = 'd2;
end
top_0 u_top_0(
    .clk(clk)         ,
//    .clk_200(clk_200)     ,
    .reset_n(reset_n)     ,
    .mode(mode)   ,// 1 ABR一三五波检测; 2 ABR阈值检测; 3 38HZ; 4 40HZ; 5 42HZ;
    
    .en(en)          ,
    .fir_en(fir_en)      ,
    .minmax_en(minmax_en)   ,
    
    .average_en_ctl(average_en_ctl)  ,
    // AERP
    .db_level(db_level)  ,
    .AERP_FINISH(AERP_FINISH),
    // ASSR
    .db_level_ASSR(db_level_ASSR) ,
    .ASSR_FINISH(ASSR_FINISH)        ,
    // ABR
    .Peak_choice_index_1_last(Peak_choice_index_1_last) ,
    .Peak_choice_index_2_last(Peak_choice_index_2_last) ,
    .Peak_choice_index_3_last(Peak_choice_index_3_last) ,
    .ABR_FINISH(ABR_FINISH)         ,
    
    .average_addrb_spi(average_addrb_spi) ,// 读出数据地址
    .average_doutb_spi(average_doutb_spi) ,// 读出数据
    .average_finish(average_finish)         ,
    .average_last(average_last)           ,
    
    // just for debug
    .ASSR_first_finish(ASSR_first_finish),
    .AERP_first_finish(AERP_first_finish),
    .corr_average_time(corr_average_time),
    .debug(debug),
    
    .DFT_last_dft(DFT_last_dft)     ,
    .DFT_last_dft_1(DFT_last_dft_1)   ,
    .DFT_last_dft_2(DFT_last_dft_2)         ,
    
    .average_average_time_ASSR(average_average_time_ASSR) ,
    .average_average_time_ABR(average_average_time_ABR),
    .average_average_time_AERP_1(average_average_time_AERP_1),
    .average_average_time_AERP_2(average_average_time_AERP_2),
    
    .corr_average_time_in(corr_average_time_in),
    .corr_max_index_final_in(corr_max_index_final_in)    ,
    .AERP_first_finish_next(AERP_first_finish_next)
//    output logic fir_ram_0_wea                     ,
//    output logic [8 : 0] fir_ram_0_addra           ,
//    output logic signed [31 : 0] fir_ram_0_dina    
    );

always_ff @(posedge clk)begin
    if(AERP_first_finish_next)begin
        $finish;
    end
end

endmodule
