`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/12/06 03:20:55
// Design Name: 
// Module Name: top_with_test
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


module top_with_test(
    input logic reset_n     ,
//    input logic [3:0]mode   ,
    
//    input logic top_0_en    ,
//    input logic fir_en      ,
//    input logic minmax_en   ,
    
//    output logic [5:0]db_level  ,
//    output logic AERP_FINISH    ,
//    output logic [4:0]db_level_ASSR ,
//    output logic ASSR_FINISH        ,
//    output logic [7:0] output_io_inde_last  ,
//    output logic output_io_last ,
//    output logic ABR_FINISH         ,
//    output logic average_finish ,
//    output logic ASSR_first_finish,
//    output logic AERP_first_finish,
    output logic fan,
    input logic clk_in1_p   ,
    input logic clk_in1_n   ,
//    input logic debug       ,
    
    input logic uart_rx   ,
	output logic uart_tx
//    output logic fir_ram_0_wea                     ,
//    output logic [8 : 0] fir_ram_0_addra           ,
//    output logic signed [31 : 0] fir_ram_0_dina     
        );
assign fan = 0;
logic locked;
logic clk   ;
  clk_1 u_clk_1
   (
    // Clock out ports
    .clk_10(clk),     // output clk_10
    .clk_200(clk_200),     // output clk_200
    // Status and control signals
    .reset(0), // input reset
    .locked(locked),       // output locked
   // Clock in ports
    .clk_in1_p(clk_in1_p),    // input clk_in1_p
    .clk_in1_n(clk_in1_n));    // input clk_in1_n

logic [3:0]mode   ;
logic top_0_en    ;
logic fir_en      ;
logic minmax_en   ;
logic average_en_ctl;
logic debug       ;
logic [7:0] Peak_choice_index_1_last ;
logic [7:0] Peak_choice_index_2_last ;
logic [7:0] Peak_choice_index_3_last ;
logic signed[12:0]average_average_time_AERP_1   ;
logic signed[12:0]average_average_time_AERP_2   ;
logic signed[12:0]average_average_time_ASSR     ;
logic signed[12:0]average_average_time_ABR      ;
logic [64:0]DFT_last_dft     ;
logic [64:0]DFT_last_dft_1   ;
logic [64:0]DFT_last_dft_2   ;
logic average_last;
logic [7:0]average_finish_cnt ;  

logic [4:0]corr_average_time_in ;
logic [7:0] corr_max_index_final_in   ;

parameter                       CLK_FRE = 10   ;//Mhz
wire                             rx_data_valid  ;
wire                             rx_data_ready  ;
wire[7:0]                        rx_data        ;
assign rx_data_ready = 1'b1;//always can receive data,
uart_rx#
(
	.CLK_FRE(CLK_FRE),
	.BAUD_RATE(115200)
) uart_rx_inst
(
	.clk                        (clk          ),
	.rst_n                      (reset_n      ),
	.rx_data                    (rx_data      ),
	.rx_data_valid              (rx_data_valid),
	.rx_data_ready              (rx_data_ready),
	.rx_pin                     (uart_rx      )
);   

localparam                       IDLE =  0  ;
localparam                       PRE =   1  ;
localparam                       SEND =  2  ;   //send HELLO ALINX\r\n
localparam                       INTR =  4  ;
localparam                       FINISH = 5 ;

logic [7 : 0] tx_data   ;
logic tx_data_valid     ;
logic tx_data_ready     ;
uart_tx#
(
	.CLK_FRE(CLK_FRE),
	.BAUD_RATE(115200)
) uart_tx_inst
(
	.clk                        (clk                 ),
	.rst_n                      (reset_n                  ),
	.tx_data                    (tx_data                  ),
	.tx_data_valid              (tx_data_valid            ),
	.tx_data_ready              (tx_data_ready            ),
	.tx_pin                     (uart_tx                  )
);


logic buffer_0_uart_wea;
logic [8 : 0] buffer_0_uart_addra;
logic signed[15 : 0] buffer_0_uart_dina;
logic [8 : 0] buffer_0_uart_addrb;
logic signed[15 : 0] buffer_0_uart_doutb;

buffer_0_uart u_buffer_0_uart (
  .clka(clk),    // input wire clka
  .wea(buffer_0_uart_wea),      // input wire [0 : 0] wea
  .addra(buffer_0_uart_addra),  // input wire [8 : 0] addra
  .dina(buffer_0_uart_dina),    // input wire [15 : 0] dina
  .clkb(clk),    // input wire clkb
  .addrb(buffer_0_uart_addrb),  // input wire [8 : 0] addrb
  .doutb(buffer_0_uart_doutb)  // output wire [15 : 0] doutb
);

logic buffer_1_uart_wea;
logic [8 : 0] buffer_1_uart_addra;
logic signed[15 : 0] buffer_1_uart_dina;
logic [8 : 0] buffer_1_uart_addrb;
logic signed[15 : 0] buffer_1_uart_doutb;

buffer_1_uart u_buffer_1_uart (
  .clka(clk),    // input wire clka
  .wea(buffer_1_uart_wea),      // input wire [0 : 0] wea
  .addra(buffer_1_uart_addra),  // input wire [8 : 0] addra
  .dina(buffer_1_uart_dina),    // input wire [15 : 0] dina
  .clkb(clk),    // input wire clkb
  .addrb(buffer_1_uart_addrb),  // input wire [8 : 0] addrb
  .doutb(buffer_1_uart_doutb)  // output wire [15 : 0] doutb
);

logic buffer_2_uart_wea;
logic [8 : 0] buffer_2_uart_addra;
logic signed[15 : 0] buffer_2_uart_dina;
logic [8 : 0] buffer_2_uart_addrb;
logic signed[15 : 0] buffer_2_uart_doutb;

buffer_2_uart u_buffer_2_uart (
  .clka(clk),    // input wire clka
  .wea(buffer_2_uart_wea),      // input wire [0 : 0] wea
  .addra(buffer_2_uart_addra),  // input wire [8 : 0] addra
  .dina(buffer_2_uart_dina),    // input wire [15 : 0] dina
  .clkb(clk),    // input wire clkb
  .addrb(buffer_2_uart_addrb),  // input wire [8 : 0] addrb
  .doutb(buffer_2_uart_doutb)  // output wire [15 : 0] doutb
);


logic [5:0]db_level ;
logic AERP_FINISH   ;

logic ABR_FINISH    ;

logic average_finish ;  

logic [4:0]db_level_ASSR ;
logic ASSR_FINISH        ;

logic ASSR_first_finish ;

logic AERP_first_finish ;
logic AERP_first_finish_next;

logic [7:0] state_mode_1;
logic [7:0] state_mode_3_4_5;
logic [7:0] state_mode_2;
logic index_mode_1      ;
logic index_mode_2      ;
logic index_mode_3      ;
logic [4:0]state_tx     ;
logic [2:0]send_cnt     ;
logic buffer_0_uart_addra_index;
logic buffer_1_uart_addra_index;
logic buffer_2_uart_addra_index;
logic mode_3_4_5_start_index;
//logic [3:0]mode_2_write_cnt;
always_ff @(posedge clk or negedge reset_n)begin
    if(!reset_n)begin
        state_mode_1 <= 'd0 ;
        
        index_mode_1 <= 0   ;
        index_mode_2 <= 0   ;
        index_mode_3 <= 0   ;
        
        send_cnt <= 'd0     ;
        state_tx <= IDLE    ;
        
        mode <= 'd0         ;
        top_0_en <= 0       ;
        fir_en <= 0         ;
        minmax_en <= 0      ;     
        average_en_ctl <= 0 ;
        debug <= 0          ;
        
        buffer_0_uart_wea <= 0  ;
        buffer_0_uart_addra <= 'd0  ;
        buffer_0_uart_dina <= 'd0   ;
        buffer_0_uart_addra_index <= 0;
        
        buffer_1_uart_wea <= 0  ;
        buffer_1_uart_addra <= 'd0  ;
        buffer_1_uart_dina <= 'd0   ;
        buffer_1_uart_addra_index <= 0;
        
        buffer_2_uart_wea <= 0  ;
        buffer_2_uart_addra <= 'd0  ;
        buffer_2_uart_dina <= 'd0   ;
        buffer_2_uart_addra_index <= 0;                
        tx_data <= 'd0;
        tx_data_valid <= 'd0;
        // mode 3 4 5 
        state_mode_3_4_5 <= 'd0     ;
        mode_3_4_5_start_index <= 0 ;
        // mode 2
        state_mode_2 <= 'd0     ;
//        mode_2_write_cnt <= 'd0 ;
        average_average_time_AERP_1 <= 'd0  ;
        average_average_time_AERP_2 <= 'd0  ;
        average_average_time_ASSR <= 'd0    ;
        average_average_time_ABR <= 'd0     ;
        
        corr_average_time_in <= 'd0     ;
        corr_max_index_final_in <= 'd0  ;
    end
    else begin
        case(state_mode_1)
            'd0:begin
                if(rx_data_valid)begin
                    if(rx_data == 'd65)begin
                        state_mode_1 <= 'd1 ;
                    end
                end
            end
            
            'd1:begin
                if(rx_data_valid)begin
                    if(rx_data == 'd1)begin
                        mode <= 'd1;   
                        state_mode_1 <= 'd6 ;
                    end
                    else if(rx_data == 'd3 || rx_data == 'd4 || rx_data == 'd5)begin
                        state_mode_1 <= 'd7 ;
                        
                        mode <= rx_data[3:0];
                    end
                    else if(rx_data == 'd2)begin
                        state_mode_1 <= 'd8 ;
                        mode <= 'd2;                        
                    end
                end                
            end
            
            'd6:begin
                if(rx_data_valid)begin
                    if(rx_data == 'd1)begin
                        average_average_time_ABR <= 'd30;
                    end
                    else if(rx_data == 'd2)begin
                        average_average_time_ABR <= 'd400;
                    end                    
                    else if(rx_data == 'd3)begin
                        average_average_time_ABR <= 'd1024;
                    end
                    else if(rx_data == 'd4)begin
                        average_average_time_ABR <= 'd2000;
                    end
                    
                    state_mode_1 <= 'd10 ;
                end
            end

            'd7:begin
                if(rx_data_valid)begin
                    average_average_time_ASSR <= rx_data;
                    state_mode_1 <= 'd10 ;
                end
            end            
            
            'd8:begin
                if(rx_data_valid)begin
                    if(rx_data == 'd1)begin
                        average_average_time_AERP_1 <= 'd330;
                    end
                    else if(rx_data == 'd2)begin
                        average_average_time_AERP_1 <= 'd550;
                    end                    
                    else if(rx_data == 'd3)begin
                        average_average_time_AERP_1 <= 'd10;
                    end                                    
                    state_mode_1 <= 'd9 ;
                end               
            end
            
            'd9:begin
                if(rx_data_valid)begin
                    if(rx_data == 'd1)begin
                        average_average_time_AERP_2 <= 'd110;
                    end
                    else if(rx_data == 'd2)begin
                        average_average_time_AERP_2 <= 'd220;
                    end                  
                    else if(rx_data == 'd3)begin
                        average_average_time_AERP_2 <= 'd10;
                    end                    
                    state_mode_1 <= 'd11 ;
                end             
            end
            
            'd11:begin
                if(rx_data_valid)begin
                    corr_average_time_in <= rx_data[4:0];
                    state_mode_1 <= 'd12 ;
                end                  
            end
            
            'd12:begin
                if(rx_data_valid)begin
                    corr_max_index_final_in <= rx_data;
                    state_mode_1 <= 'd10 ;
                end                  
            end            
            
            'd10:begin
                if(rx_data_valid)begin
                    if(rx_data == 'd1)begin
                        fir_en <= 'd1;
                        if(mode == 'd1)begin
                            state_mode_1 <= 'd2 ;
                        end
                        else if(mode == 'd2)begin
                            state_mode_1 <= 'd5 ;
                        end
                        else if(mode == 'd3 || mode == 'd4 || mode == 'd5)begin
                            state_mode_1 <= 'd4 ;
                        end
                    end
                    else if(rx_data == 'd0)begin
                        fir_en <= 'd0;
                        if(mode == 'd1)begin
                            state_mode_1 <= 'd2 ;
                        end
                        else if(mode == 'd2)begin
                            state_mode_1 <= 'd5 ;
                        end
                        else if(mode == 'd3 || mode == 'd4 || mode == 'd5)begin
                            state_mode_1 <= 'd4 ;
                        end                        
                    end                  
                end            
            end
            
            'd2:begin
                if(buffer_0_uart_addra < 'd128)begin
                    if(rx_data_valid == 'd1)begin
                        if(index_mode_1 == 0)begin
                            index_mode_1 <= 1       ;
                            buffer_0_uart_wea <= 0  ;
                            buffer_0_uart_dina[7:0] <= rx_data;
                            if(buffer_0_uart_addra_index == 0)begin
                                buffer_0_uart_addra_index <= 1;
                            end
                            else begin
                                buffer_0_uart_addra <= buffer_0_uart_addra + 'd1;
                            end
                        end
                        else if(index_mode_1 == 1)begin
                            index_mode_1 <= 0       ;
                            buffer_0_uart_wea <= 1  ;
                            buffer_0_uart_dina[15:8] <= rx_data;
                            if(buffer_0_uart_addra == 'd127)begin
                                state_mode_1 <= 'd3 ;
                                mode <= 'd1         ;
                                top_0_en <= 1       ;
//                                fir_en <= 0         ;
                                minmax_en <= 1      ;
                                average_en_ctl <= 1 ;
                            end
                        end
                    end
                end       
                else begin 
                    buffer_0_uart_addra_index <= 0;
                    state_mode_1 <= 'd3 ;
                    mode <= 'd1         ;
                    top_0_en <= 1       ;
//                    fir_en <= 0         ;
                    minmax_en <= 1      ;   
                    average_en_ctl <= 1 ;                   
                end     
            end
        
            'd3:begin
                top_0_en <= 0   ;
                case(state_tx)
                   // en信号在这里加
                    IDLE:
                    begin
                        if(ABR_FINISH == 'd1)begin
                            state_tx <= SEND  ;
                        end
                    end
                   
                    SEND:
                    begin
                        if(tx_data_ready == 1'b1 && send_cnt == 'd3)begin    //Send 12 bytes data
                            state_tx <= FINISH      ;
                            tx_data_valid <= 1'b0   ;
                        end
                        else if(tx_data_ready)begin//last byte sent is complete
                            send_cnt <= send_cnt + 'd1    ; //Send data counter
                            tx_data_valid <= 1'b1   ;
                            if(send_cnt == 'd0)begin
                                tx_data <= Peak_choice_index_1_last;
                            end
                            else if(send_cnt == 'd1)begin
                                tx_data <= Peak_choice_index_2_last;
                            end              
                            else if(send_cnt == 'd2)begin
                                tx_data <= Peak_choice_index_3_last;
                            end                             
                        end                    
                    end
                    
                    FINISH:
                    begin
                        state_tx <= state_tx ;
                    end  
                          
                    default:state_tx <= IDLE  ;
                    
                endcase                
            end        
            
            'd4:begin
                case(state_mode_3_4_5)
                
                'd0:begin

                    if(buffer_0_uart_addra < 'd488)begin
                        if(rx_data_valid == 'd1)begin
                            if(index_mode_1 == 0)begin
                                index_mode_1 <= 1       ;
                                buffer_0_uart_wea <= 0  ;
                                buffer_0_uart_dina[7:0] <= rx_data;
                                if(buffer_0_uart_addra_index == 0)begin
                                    buffer_0_uart_addra_index <= 1;
                                end
                                else begin
                                    buffer_0_uart_addra <= buffer_0_uart_addra + 'd1;
                                end
                            end
                            else if(index_mode_1 == 1)begin
                                index_mode_1 <= 0       ;
                                buffer_0_uart_wea <= 1  ;
                                buffer_0_uart_dina[15:8] <= rx_data;
                                if(buffer_0_uart_addra == 'd487)begin
                                    state_mode_3_4_5 <= 'd1 ;
                                    average_en_ctl <= 1     ;
                                    buffer_0_uart_addra_index <= 0;
                                    if(!mode_3_4_5_start_index)begin
                                        top_0_en <= 1           ;
                                        mode_3_4_5_start_index <= 1;
//                                        fir_en <= 0         ;
                                        minmax_en <= 0      ;                                             
                                    end
                                end
                            end
                        end
                    end       
                    else begin 
                        state_mode_3_4_5 <= 'd1 ;
                        average_en_ctl <= 1     ;
                        buffer_0_uart_addra_index <= 0;
                        if(!mode_3_4_5_start_index)begin
                            top_0_en <= 1           ;
                            mode_3_4_5_start_index <= 1;
//                            fir_en <= 0         ;
                            minmax_en <= 0      ;                                   
                        end
                    end
                end
                'd1:begin
                    top_0_en <= 0;
                    buffer_0_uart_wea <= 0  ;
                    buffer_0_uart_addra <= 'd0  ;
                    buffer_0_uart_dina <= 'd0   ;
                    
                    if(average_last)begin
                        state_mode_3_4_5 <= 'd2 ;
                        average_en_ctl <= 0     ;
                    end
                end
                
                'd2:begin
                    if(average_finish)begin
                        state_mode_3_4_5 <= 'd3 ;
                    end        
                    else begin
                        state_mode_3_4_5 <= 'd0 ;
                    end            
                end                
                
                'd3:begin
                    if(ASSR_first_finish)begin
                        state_mode_3_4_5 <= 'd0 ;
                    end
                    else if(ASSR_FINISH)begin
                        state_mode_3_4_5 <= 'd4 ;
                    end
                end
                
                'd4:begin
                    case(state_tx)
                       // en信号在这里加
                        IDLE:
                        begin
                            state_tx <= SEND  ;
                        end
                       
                        SEND:
                        begin
                            if(tx_data_ready == 1'b1 && send_cnt == 'd1)begin    //Send 12 bytes data
                                state_tx <= FINISH      ;
                                tx_data_valid <= 1'b0   ;
                            end
                            else if(tx_data_ready)begin//last byte sent is complete
                                send_cnt <= send_cnt + 'd1    ; //Send data counter
                                tx_data_valid <= 1'b1   ;
                                if(send_cnt == 'd0)begin
                                    tx_data <= {{3{1'b0}},db_level_ASSR};
                                end                            
                            end                    
                        end
                        
                        FINISH:
                        begin
                            state_tx <= state_tx ;
                        end  
                              
                        default:state_tx <= IDLE  ;
                        
                    endcase                      
                end
                
                endcase
            end
            
            'd5:begin
                case(state_mode_2)
                    'd0:begin
                        if((average_finish_cnt % 3) == 'd0)begin
                            if(buffer_0_uart_addra < 'd128)begin
                                if(rx_data_valid == 'd1)begin
                                    if(index_mode_1 == 0)begin
                                        index_mode_1 <= 1       ;
                                        buffer_0_uart_wea <= 0  ;
                                        buffer_0_uart_dina[7:0] <= rx_data  ;
                                        if(buffer_0_uart_addra_index == 0)begin
                                            buffer_0_uart_addra_index <= 1  ;
                                        end
                                        else begin
                                            buffer_0_uart_addra <= buffer_0_uart_addra + 'd1;
                                        end
                                    end
                                    else if(index_mode_1 == 1)begin
                                        index_mode_1 <= 0       ;
                                        buffer_0_uart_wea <= 1  ;
                                        buffer_0_uart_dina[15:8] <= rx_data;
                                        
                                        if(buffer_0_uart_addra == 'd127)begin
                                            state_mode_2 <= 'd1 ;
                                            average_en_ctl <= 1     ;
                                            buffer_0_uart_addra_index <= 0;
                                            if(!mode_3_4_5_start_index)begin
                                                top_0_en <= 1           ;
                                                mode_3_4_5_start_index <= 1;
//                                                fir_en <= 0         ;
                                                minmax_en <= 0      ;                                             
                                            end
                                        end
                                    end
                                end
                            end       
                            else begin 
                                state_mode_2 <= 'd1     ;
                                average_en_ctl <= 1     ;
                                buffer_0_uart_addra_index <= 0;
                                if(!mode_3_4_5_start_index)begin
                                    top_0_en <= 1               ;
                                    mode_3_4_5_start_index <= 1 ;
//                                    fir_en <= 0         ;
                                    minmax_en <= 0      ;                                   
                                end
                            end
                        end
                        
                        else if((average_finish_cnt % 3) == 'd1)begin
                            if(buffer_1_uart_addra < 'd128)begin
                                if(rx_data_valid == 'd1)begin
                                    if(index_mode_2 == 0)begin
                                        index_mode_2 <= 1       ;
                                        buffer_1_uart_wea <= 0  ;
                                        buffer_1_uart_dina[7:0] <= rx_data  ;
                                        if(buffer_1_uart_addra_index == 0)begin
                                            buffer_1_uart_addra_index <= 1  ;
                                        end
                                        else begin
                                            buffer_1_uart_addra <= buffer_1_uart_addra + 'd1;
                                        end
                                    end
                                    else if(index_mode_2 == 1)begin
                                        index_mode_2 <= 0       ;
                                        buffer_1_uart_wea <= 1  ;
                                        
                                        buffer_1_uart_dina[15:8] <= rx_data;
                                        if(buffer_1_uart_addra == 'd127)begin
                                            buffer_1_uart_addra_index <= 0;
                                            state_mode_2 <= 'd1 ;
                                            average_en_ctl <= 1 ;
                                        end
                                    end
                                end
                            end       
                            else begin 
                                state_mode_2 <= 'd1     ;
                                average_en_ctl <= 1     ;
                                buffer_1_uart_addra_index <= 0;
                            end
                        end               
                        
                        else if((average_finish_cnt % 3) == 'd2)begin
                            if(buffer_2_uart_addra < 'd128)begin
                                if(rx_data_valid == 'd1)begin
                                    if(index_mode_3 == 0)begin
                                        index_mode_3 <= 1       ;
                                        buffer_2_uart_wea <= 0  ;
                                        buffer_2_uart_dina[7:0] <= rx_data  ;
                                        if(buffer_2_uart_addra_index == 0)begin
                                            buffer_2_uart_addra_index <= 1  ;
                                        end
                                        else begin
                                            buffer_2_uart_addra <= buffer_2_uart_addra + 'd1;
                                        end
                                    end
                                    else if(index_mode_3 == 1)begin
                                        index_mode_3 <= 0       ;
                                        buffer_2_uart_wea <= 1  ;
                                        buffer_2_uart_dina[15:8] <= rx_data;
                                        
                                        if(buffer_2_uart_addra == 'd127)begin
                                            buffer_2_uart_addra_index <= 0;
                                            state_mode_2 <= 'd1 ;
                                            average_en_ctl <= 1 ;
                                        end
                                    end
                                end
                            end       
                            else begin 
                                state_mode_2 <= 'd1     ;
                                average_en_ctl <= 1     ;
                                buffer_2_uart_addra_index <= 0;
                            end
                        end                                 
                    end
                    
                    'd1:begin
                        top_0_en <= 0               ;
                        buffer_0_uart_wea <= 0      ;
                        buffer_0_uart_addra <= 'd0  ;
                        buffer_0_uart_dina <= 'd0   ;
                        buffer_1_uart_wea <= 0  ;
                        buffer_1_uart_addra <= 'd0  ;
                        buffer_1_uart_dina <= 'd0   ;
                        buffer_2_uart_wea <= 0  ;
                        buffer_2_uart_addra <= 'd0  ;
                        buffer_2_uart_dina <= 'd0   ;
                        if(average_last)begin
                            state_mode_2 <= 'd2 ;
                            average_en_ctl <= 0 ;
                        end
                    end
                    
                    'd2:begin
                        if(average_finish)begin
                            if(((average_finish_cnt % 3) == 'd0) || ((average_finish_cnt % 3) == 'd1))begin
                                state_mode_2 <= 'd0 ;
                            end
                            else begin
                                state_mode_2 <= 'd3 ;
                            end
                        end        
                        else begin
                            state_mode_2 <= 'd0     ;
                        end
                    end
               
                    'd3:begin
                        if(AERP_first_finish)begin
                            state_mode_2 <= 'd0 ;
                        end
                        else if(AERP_first_finish_next)begin
                            state_mode_2 <= 'd4 ;
                        end
                        else if(AERP_FINISH)begin
                            state_mode_2 <= 'd5 ;
                        end
                    end
     
                    'd4:begin
                        case(state_tx)
                           // en信号在这里加
                            IDLE:
                            begin
                                state_tx <= SEND  ;
                            end
                           
                            SEND:
                            begin
                                if(tx_data_ready == 1'b1 && send_cnt == 'd1)begin    //Send 12 bytes data
                                    state_tx <= FINISH      ;
                                    tx_data_valid <= 1'b0   ;
                                end
                                else if(tx_data_ready)begin//last byte sent is complete
                                    send_cnt <= send_cnt + 'd1    ; //Send data counter
                                    tx_data_valid <= 1'b1   ;
                                    if(send_cnt == 'd0)begin
                                        tx_data <= 'd100;
                                    end                            
                                end                    
                            end
                            
                            FINISH:
                            begin
                                state_tx <= IDLE    ;
                                state_mode_2 <= 'd0 ;
                                tx_data_valid <= 1'b0   ;
                                tx_data <= 'd0      ;
                                send_cnt <= 'd0;
                            end  
                                  
                            default:state_tx <= IDLE  ;
                            
                        endcase                      
                    end     
                    
                    'd5:begin
                        case(state_tx)
                           // en信号在这里加
                            IDLE:
                            begin
                                state_tx <= SEND  ;
                            end
                           
                            SEND:
                            begin
                                if(tx_data_ready == 1'b1 && send_cnt == 'd1)begin    //Send 12 bytes data
                                    state_tx <= FINISH      ;
                                    tx_data_valid <= 1'b0   ;
                                end
                                else if(tx_data_ready)begin//last byte sent is complete
                                    send_cnt <= send_cnt + 'd1    ; //Send data counter
                                    tx_data_valid <= 1'b1   ;
                                    if(send_cnt == 'd0)begin
                                        tx_data <= {{2{1'b0}},db_level};
                                    end                            
                                end                    
                            end
                            
                            FINISH:
                            begin
                                state_tx <= state_tx ;
                            end  
                                  
                            default:state_tx <= IDLE  ;
                            
                        endcase                      
                    end
                
                endcase
            end
            
        default: state_mode_1 <= 'd0 ;
        
        endcase
    end
end

//ila_0 u_ila_0 (
//	.clk(clk_200), // input wire clk

//	.probe0(rx_data), // input wire [7:0]  probe0  
//	.probe1(rx_data_valid), // input wire [0:0]  probe1 
//	.probe2(tx_data), // input wire [7:0]  probe2 
//	.probe3(tx_data_valid), // input wire [0:0]  probe3 
//	.probe4(tx_data_ready), // input wire [0:0]  probe4 
//	.probe5(buffer_0_uart_wea), // input wire [0:0]  probe5 
//	.probe6(buffer_0_uart_addra), // input wire [8:0]  probe6 
//	.probe7(buffer_0_uart_dina), // input wire [15:0]  probe7 
//	.probe8(buffer_0_uart_addrb), // input wire [8:0]  probe8 
//	.probe9(buffer_0_uart_doutb), // input wire [15:0]  probe9 
//	.probe10(index_mode_1), // input wire [0:0]  probe10
//	.probe11(state_mode_1), // input wire [7:0]  probe11 
//	.probe12(state_tx), // input wire [4:0]  probe12 
//	.probe13(send_cnt), // input wire [2:0]  probe13	
//	.probe14(Peak_choice_index_1_last), // input wire [7:0]  probe14 
//	.probe15(Peak_choice_index_2_last), // input wire [7:0]  probe15 
//	.probe16(Peak_choice_index_3_last), // input wire [7:0]  probe16 
//	.probe17(ABR_FINISH), // input wire [0:0]  probe17	
//	.probe18(DFT_last_dft_1), // input wire [64:0]  probe18 
//	.probe19(DFT_last_dft_2), // input wire [64:0]  probe19 
//	.probe20(DFT_last_dft), // input wire [64:0]  probe20 
//	.probe21(ASSR_first_finish), // input wire [0:0]  probe21 
//	.probe22(ASSR_FINISH), // input wire [0:0]  probe22	
//	.probe23(buffer_1_uart_wea), // input wire [0:0]  probe23 
//	.probe24(buffer_1_uart_addra), // input wire [8:0]  probe24 
//	.probe25(buffer_1_uart_dina), // input wire [15:0]  probe25 
//	.probe26(buffer_1_uart_addrb), // input wire [8:0]  probe26 
//	.probe27(buffer_1_uart_doutb), // input wire [15:0]  probe27 
//	.probe28(buffer_2_uart_wea), // input wire [0:0]  probe28 
//	.probe29(buffer_2_uart_addra), // input wire [8:0]  probe29 
//	.probe30(buffer_2_uart_dina), // input wire [15:0]  probe30 
//	.probe31(buffer_2_uart_addrb), // input wire [8:0]  probe31 
//	.probe32(buffer_2_uart_doutb), // input wire [15:0]  probe32 
//	.probe33(state_mode_3_4_5), // input wire [7:0]  probe33 
//	.probe34(state_mode_2), // input wire [7:0]  probe34 
//	.probe35(index_mode_2), // input wire [0:0]  probe35 
//	.probe36(index_mode_3), // input wire [0:0]  probe36 
//	.probe37(AERP_first_finish), // input wire [0:0]  probe37 
//	.probe38(AERP_FINISH), // input wire [0:0]  probe38	
//	.probe39(mode), // input wire [3:0]  probe39
//	.probe40(average_finish_cnt), // input wire [7:0]  probe40 
//	.probe41(average_last), // input wire [0:0]  probe41 
//	.probe42(average_finish), // input wire [0:0]  probe42	
//	.probe43(corr_max_index_final_in) // input wire [7:0]  probe43
//);


logic spi_finish    ;
logic [7:0]spi_cnt  ;// 作为延时使用

logic [8:0]average_addrb_spi        ;// 读出数据地址
logic signed[15:0]average_doutb_spi ;// 读出数据

logic [4:0]corr_average_time;

logic [3:0]assr_test_cnt    ;
always_ff @(posedge clk or negedge reset_n)begin
    if(!reset_n)begin
        assr_test_cnt <= 'd0;
    end
    else begin
        if(ASSR_first_finish)begin
            assr_test_cnt <= assr_test_cnt + 'd1;
        end
    end
end


always_comb begin
    if(mode == 'd1)begin
        average_doutb_spi = buffer_0_uart_doutb;
    end
    else if(mode == 'd2)begin
        if(average_finish_cnt % 3 == 'd0)begin
            average_doutb_spi = buffer_0_uart_doutb;
        end
        else if(average_finish_cnt % 3 == 'd1)begin
            average_doutb_spi = buffer_1_uart_doutb;
        end
        else if(average_finish_cnt % 3 == 'd2)begin
            average_doutb_spi = buffer_2_uart_doutb;
        end    
        else begin
            average_doutb_spi = buffer_0_uart_doutb;
        end    
    end
    else if(mode == 'd3 || mode == 'd4 || mode == 'd5)begin
        average_doutb_spi = buffer_0_uart_doutb;
    end
    else begin
        average_doutb_spi = 'd0;
    end
end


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

always_comb begin
    if(mode == 'd1 || ((mode == 'd2) && (average_finish_cnt % 3 == 'd0))|| mode == 'd3 || mode == 'd4 || mode == 'd5)begin
        buffer_0_uart_addrb = average_addrb_spi    ;
    end  
    else begin
        buffer_0_uart_addrb = 'd0;
    end
end

always_comb begin
    if(((mode == 'd2) && (average_finish_cnt % 3 == 'd1)))begin
        buffer_1_uart_addrb = average_addrb_spi    ;
    end  
    else begin
        buffer_1_uart_addrb = 'd0;
    end
end

always_comb begin
    if(((mode == 'd2) && (average_finish_cnt % 3 == 'd2)))begin
        buffer_2_uart_addrb = average_addrb_spi    ;
    end  
    else begin
        buffer_2_uart_addrb = 'd0                   ;
    end
end


top_0 u_top_0(
    .clk(clk)           ,
    .clk_200(clk_200)   ,
    .reset_n(reset_n)   ,
    .mode(mode)         ,
    
    .en(top_0_en)   ,
    .fir_en(fir_en) ,
    .minmax_en(minmax_en)   ,
    .average_en_ctl(average_en_ctl),
    
    .db_level(db_level) ,
    .AERP_FINISH(AERP_FINISH),
    
    .db_level_ASSR(db_level_ASSR),
    .ASSR_FINISH(ASSR_FINISH),
    .average_last(average_last),
    
    .Peak_choice_index_1_last(Peak_choice_index_1_last) ,
    .Peak_choice_index_2_last(Peak_choice_index_2_last) ,
    .Peak_choice_index_3_last(Peak_choice_index_3_last) ,  
    .DFT_last_dft(DFT_last_dft),    
    .DFT_last_dft_1(DFT_last_dft_1),   
    .DFT_last_dft_2(DFT_last_dft_2),   
    
    .ABR_FINISH(ABR_FINISH)     ,
    
    .average_addrb_spi(average_addrb_spi),
    .average_doutb_spi(average_doutb_spi),
    .average_finish(average_finish),
    
    .ASSR_first_finish(ASSR_first_finish),
    .AERP_first_finish(AERP_first_finish),
    .AERP_first_finish_next(AERP_first_finish_next),
    .corr_average_time(corr_average_time),
    .debug(debug),
    
    .average_average_time_AERP_1(average_average_time_AERP_1),
    .average_average_time_AERP_2(average_average_time_AERP_2),
    .average_average_time_ASSR(average_average_time_ASSR),
    .average_average_time_ABR(average_average_time_ABR),
    
    .corr_average_time_in(corr_average_time_in),
    .corr_max_index_final_in(corr_max_index_final_in)
//    .fir_ram_0_wea(fir_ram_0_wea)         ,
//    .fir_ram_0_addra(fir_ram_0_addra)     ,
//    .fir_ram_0_dina(fir_ram_0_dina)     
    
    );    

endmodule
