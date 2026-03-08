`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/11/13 14:22:51
// Design Name: 
// Module Name: PE_control_0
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


module PE_control_0
#(cw_len = 69, datawidth = 16, PE_num = 1, mac_num = 5, sum_num = PE_num * mac_num, moudle_num = 1)
(
    input logic clk               ,
    input logic en                ,
    input logic rst_n             ,
    input logic rst_n_crl         ,
    
    input logic mode              ,
    input logic hold                   ,
    input logic [13:0]Head_address[1:0],
    input logic [11:0]len              ,
    input logic [13:0]out_address      ,
    input logic [3:0]reduce_width      ,
//    input logic reduce_sign            ,
    
    output logic [13:0]addra_rom_ram_array             ,// 写入数据地址
    output logic signed[15:0]dina_rom_ram_array        ,// 写入数据
    output logic wea                                   ,
    output logic [13:0]addrb_rom_ram_array_data        ,// 读出数据地址
    output logic [13:0]addrb_rom_ram_array_weight      ,// 读出数据地址
    input logic signed[15:0]doutb_rom_ram_array_data   ,// 读出数据
    input logic signed[15:0]doutb_rom_ram_array_weight ,// 读出数据
    
    output logic last   ,
    
    input logic corr    ,// 加
    input logic dft     ,
    input logic void_conv,
    input logic fir,
    
    output logic signed [31:0]corr_data,
    output logic signed [31:0]dft_Real,
    output logic signed [31:0]dft_Imaginary,
    // debug
    output logic signed[31:0]sum_result
    );
    
    logic [7:0]state    ;
    logic signed[datawidth - 1:0]data[sum_num - 1:0]    ;
    logic signed[datawidth - 1:0]weight[sum_num - 1:0]  ;
    logic signed[2 * datawidth - 1:0]sum[PE_num - 1:0]  ;
    PE_array u_PE_array
    (
        .mode(mode)    ,
        .data(data)    ,
        .weight(weight),
        .sum(sum)
    );   
    
//    logic signed[31:0]sum_result;
    logic signed[15:0]result;
    
    logic [13:0]addra_rom_ram_array_cnt;
    logic [13:0]addrb_rom_ram_array_data_cnt;
    logic [13:0]addrb_rom_ram_array_weight_cnt;
    
    logic Real_Imaginary_index;
    integer i;
    integer j;
    
    logic fir_index;
    logic signed[datawidth - 1:0]fir_data;
    always_ff @(posedge clk)begin
        if(!rst_n)begin
            state <= 'd0;
            for(i = 0; i < sum_num; i = i + 1)begin
                data[i] <= 'd0;
                weight[i] <= 'd0;
            end    
            addra_rom_ram_array <= 'd0;
            dina_rom_ram_array <= 'd0;     
            wea <= 0; 
            addrb_rom_ram_array_data <= 'd0 ;
            addrb_rom_ram_array_weight <= 'd0;
            sum_result <= 'd0   ;
            
            addra_rom_ram_array_cnt <= 'd0  ;
            addrb_rom_ram_array_data_cnt <= 'd0 ;
            addrb_rom_ram_array_weight_cnt <= 'd0   ;
            
            last <= 'd0 ;
            
            // for dft
            Real_Imaginary_index <= 0;
            corr_data <= 'd0;
            dft_Real <= 'd0 ;
            dft_Imaginary <= 'd0;
        end
        else if(!rst_n_crl)begin
            state <= 'd0    ;
            for(i = 0; i < sum_num; i = i + 1)begin
                data[i] <= 'd0;
                weight[i] <= 'd0;
            end    
            addra_rom_ram_array <= 'd0;
            dina_rom_ram_array <= 'd0;     
            wea <= 0; 
            addrb_rom_ram_array_data <= 'd0 ;
            addrb_rom_ram_array_weight <= 'd0;
            sum_result <= 'd0   ;
            
            addra_rom_ram_array_cnt <= 'd0  ;
            addrb_rom_ram_array_data_cnt <= 'd0 ;
            addrb_rom_ram_array_weight_cnt <= 'd0   ;
            
            last <= 'd0 ;
            
            // for dft
            Real_Imaginary_index <= 0;
            corr_data <= 'd0;
            dft_Real <= 'd0 ;
            dft_Imaginary <= 'd0;        
        end
        else begin
            case(state)

            'd0:begin
                if(en)begin    
                    state <= 'd1;
//                    sum_result <= 'd0   ;
                    addrb_rom_ram_array_data <= Head_address[0]     ;
                    addrb_rom_ram_array_weight <= Head_address[1]   ;
                    addra_rom_ram_array <= out_address  ;
                    last <= 'd0 ;
                    dina_rom_ram_array <= 'd0   ;
                    wea <= 0;
                    addra_rom_ram_array_cnt <= 'd0  ;
                    if(wea)begin
                        sum_result <= 'd0;
                    end
                    for(j = 0; j < sum_num; j = j + 1)begin
                        data[j] <= 'd0;
                        weight[j] <= 'd0;
                    end                        
                end    
            end
            
            'd1:begin

                if(addra_rom_ram_array_cnt < len - 1)begin
                    addra_rom_ram_array_cnt <= addra_rom_ram_array_cnt + 'd1    ;
                    if(void_conv)begin
                        addrb_rom_ram_array_data <= addrb_rom_ram_array_data + 'd2  ;
                    end
                    else begin
                        addrb_rom_ram_array_data <= addrb_rom_ram_array_data + 'd1  ;
                    end
                    addrb_rom_ram_array_weight <= addrb_rom_ram_array_weight + 'd1;
                    state <= 'd2;
                end
                else begin
                    state <= 'd3;
                end
            end            

            'd2:begin
                if(addra_rom_ram_array_cnt < len - 1)begin
                    addra_rom_ram_array_cnt <= addra_rom_ram_array_cnt + 'd1    ;
                    if(void_conv)begin
                        addrb_rom_ram_array_data <= addrb_rom_ram_array_data + 'd2  ;
                    end
                    else begin
                        addrb_rom_ram_array_data <= addrb_rom_ram_array_data + 'd1  ;
                    end
                    addrb_rom_ram_array_weight <= addrb_rom_ram_array_weight + 'd1;
                    if(fir)begin
                        if(addrb_rom_ram_array_data == 'd1)begin
                            data[addra_rom_ram_array_cnt - 1] <= 'd0;
                        end
                        else if(addrb_rom_ram_array_data > 'd1)begin
                            data[addra_rom_ram_array_cnt - 1] <= doutb_rom_ram_array_data - fir_data;
                        end
                    end
                    else begin
                        data[addra_rom_ram_array_cnt - 1] <= doutb_rom_ram_array_data   ;
                    end
                    weight[addra_rom_ram_array_cnt - 1] <= doutb_rom_ram_array_weight;
                end
                else begin
                    state <= 'd3;
                    if(fir)begin
                        data[addra_rom_ram_array_cnt - 1] <= doutb_rom_ram_array_data - fir_data;
                    end
                    else begin
                        data[addra_rom_ram_array_cnt - 1] <= doutb_rom_ram_array_data   ;
                    end
                    weight[addra_rom_ram_array_cnt - 1] <= doutb_rom_ram_array_weight;                    
                end
            end
            
            'd3:begin
                if(fir)begin
                    if(addrb_rom_ram_array_data == 'd1)begin
                        data[addra_rom_ram_array_cnt] <= 'd0;
                    end
                    else if(addrb_rom_ram_array_data > 'd1)begin
                        data[addra_rom_ram_array_cnt] <= doutb_rom_ram_array_data - fir_data;
                    end
                end
                else begin
                    data[addra_rom_ram_array_cnt] <= doutb_rom_ram_array_data   ;
                end            
//                data[addra_rom_ram_array_cnt] <= doutb_rom_ram_array_data   ;
                weight[addra_rom_ram_array_cnt] <= doutb_rom_ram_array_weight;
                state <= 'd4;
            end            

            'd4:begin
                state <= 'd5;
                sum_result <= sum_result + sum[0];
                last <= 1   ;
            end   

            'd5:begin
                state <= 'd0;
                last <= 0   ;
                if((!hold) && (!dft))begin
                    if(corr)begin
                        corr_data <= sum_result;
                    end
                    else begin
                        dina_rom_ram_array <= result   ;
                    end
                    wea <= 1; 
                end
                else if((!hold) && dft &&(!Real_Imaginary_index))begin
                    dft_Real <= sum_result      ;
                    Real_Imaginary_index <= 1   ;
                    sum_result <= 'd0;
                end
                else if((!hold) && dft && Real_Imaginary_index)begin
                    dft_Imaginary <= sum_result ;
                end
            end  
            
            default: state <= 'd0;  // 默认情况
            
            endcase
        end
    end


    always_ff @(posedge clk)begin
        if(!rst_n)begin
            fir_index <= 'd0;
            fir_data <= 'd0;
        end
        else if(!rst_n_crl)begin
            fir_index <= 'd0;
            fir_data <= 'd0;
        end
        else if(fir && (!fir_index) && (addrb_rom_ram_array_data == 'd1))begin
            fir_data <= doutb_rom_ram_array_data;
            fir_index <= 1;
        end
    end

    always @(*) begin
        // 动态位扩展
        case (reduce_width)
            'd1: result = {{{sum_result[31]}}, sum_result[29:15]}   ;
            'd2: result = {{{sum_result[31]}}, sum_result[22:8]}    ;
            'd3: result = {{{sum_result[31]}}, sum_result[14:0]}    ;
            'd10: result = {{1{sum_result[31]}}, sum_result[24:10]} ;
            'd9: result = {{1{sum_result[31]}}, sum_result[24:10]}  ;// 'd9: result = {{9{sum_result[31]}}, sum_result[8:9]}   ;
            default: result = {{{sum_result[31]}}, sum_result[14:0]};  // 默认情况
        endcase
    end   

endmodule
