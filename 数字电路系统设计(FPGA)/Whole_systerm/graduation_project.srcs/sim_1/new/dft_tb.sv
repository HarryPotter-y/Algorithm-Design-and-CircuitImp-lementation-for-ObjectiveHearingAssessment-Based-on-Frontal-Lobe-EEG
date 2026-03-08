`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/11/29 05:51:38
// Design Name: 
// Module Name: dft_tb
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


module dft_tb();

logic clk               ;
logic write_finish      ;

logic wea               ;
logic [13:0]addra       ;
logic signed[15:0]dina  ;
logic [13:0]addrb       ;
logic signed[15:0]doutb ;

logic rst_n             ;
logic reset_n           ;
 
initial begin
  reset_n      = 1 ;
  #5 reset_n   = 0 ;
  #20 reset_n   = 1;
end

always begin
  #50 clk = 0 ;
  #50 clk = 1 ;
end

sync_async_reset u_sync_async_reset
(
    .clock(clk), 
    .reset_n(reset_n), 
    .rst_n(rst_n)
    );

activation_ram u_activation_ram (
  .clka(clk),    // input wire clka
  .wea(wea),      // input wire [0 : 0] wea
  .addra(addra),  // input wire [13 : 0] addra
  .dina(dina),    // input wire [15 : 0] dina
  .clkb(clk),    // input wire clkb
  .addrb(addrb),  // input wire [13 : 0] addrb
  .doutb(doutb)  // output wire [15 : 0] doutb
);


logic [8 : 0] rom_488_test_addra    ;
logic signed[15 : 0] rom_488_test_douta   ;
rom_488_test u_rom_488_test (
  .clka(clk),    // input wire clka
  .addra(rom_488_test_addra),  // input wire [8 : 0] addra
  .douta(rom_488_test_douta)  // output wire [15 : 0] douta
);

logic rom_array_clk[17:0];
logic [13 : 0] rom_array_addrb[17:0];
logic signed[15 : 0] rom_array_doutb[17:0];
assign rom_array_clk[3] = clk;


 rom_array u_rom_array(
    .clk(rom_array_clk),
    .addrb(rom_array_addrb),
    .doutb(rom_array_doutb)
    );

logic PE_control_0_en                ;
logic PE_control_0_mode              ;
logic PE_control_0_hold                   ;
logic [13:0]PE_control_0_Head_address[1:0];
logic [11:0]PE_control_0_len              ;
logic [13:0]PE_control_0_out_address      ;
logic [3:0]PE_control_0_reduce_width      ;

logic [13:0]PE_control_0_addra_rom_ram_array             ;// 写入数据地址
logic signed[15:0]PE_control_0_dina_rom_ram_array        ;// 写入数据
logic PE_control_0_wea                                   ;
logic [13:0]PE_control_0_addrb_rom_ram_array_data        ;// 读出数据地址
logic [13:0]PE_control_0_addrb_rom_ram_array_weight      ;// 读出数据地址
logic signed[15:0]PE_control_0_doutb_rom_ram_array_data   ;// 读出数据
logic signed[15:0]PE_control_0_doutb_rom_ram_array_weight ;// 读出数据
logic signed[31:0]sum_result;
logic PE_control_0_last;
logic void_conv    ;
logic dft     ;
assign void_conv = 0;
assign dft = 1;
PE_control_0 u_PE_control_0
(
    .clk(clk)               ,
    .en(PE_control_0_en)                ,
    .rst_n(rst_n)             ,
    .rst_n_crl(rst_n)         ,
    
    .mode(PE_control_0_mode)              ,
    .hold(PE_control_0_hold)                   ,
    .Head_address(PE_control_0_Head_address)   ,
    .len(PE_control_0_len)              ,
    .out_address(PE_control_0_out_address)      ,
    .reduce_width(PE_control_0_reduce_width)      ,
    
    .addra_rom_ram_array(PE_control_0_addra_rom_ram_array)             ,// 写入数据地址
    .dina_rom_ram_array(PE_control_0_dina_rom_ram_array)        ,// 写入数据
    .wea(PE_control_0_wea)                                   ,
    .addrb_rom_ram_array_data(PE_control_0_addrb_rom_ram_array_data)        ,// 读出数据地址
    .addrb_rom_ram_array_weight(PE_control_0_addrb_rom_ram_array_weight)      ,// 读出数据地址
    .doutb_rom_ram_array_data(PE_control_0_doutb_rom_ram_array_data)   ,// 读出数据
    .doutb_rom_ram_array_weight(PE_control_0_doutb_rom_ram_array_weight) ,// 读出数据
    
    .last(PE_control_0_last),
    .void_conv(void_conv)   ,
    .dft(dft)     ,
    
    .dft_Real(dft_Real),
    .dft_Imaginary(dft_Imaginary),
    
    .sum_result(sum_result)
    );

//assign addrb = PE_control_0_addrb_rom_ram_array_data;
//assign PE_control_0_doutb_rom_ram_array_data = doutb;
assign rom_488_test_addra = PE_control_0_addrb_rom_ram_array_data[8:0];
assign PE_control_0_doutb_rom_ram_array_data = rom_488_test_douta;

assign rom_array_addrb[3] = PE_control_0_addrb_rom_ram_array_weight;
assign PE_control_0_doutb_rom_ram_array_weight = rom_array_doutb[3];

logic FIR_filter_en       ;
logic [11:0]FIR_filter_len_of_coff   ;
logic [11:0]FIR_filter_len_of_num    ;

logic [11:0]FIR_filter_offset_num   ;

logic [2:0]FIR_filter_len_of_num_o  ;

logic [3:0]FIR_filter_reduce_width_in;
logic [3:0]FIR_filter_reduce_width_out ;

logic FIR_filter_write_en           ;
logic FIR_filter_hold               ;

logic  [13:0]FIR_filter_addra_header[1:0] ;
logic [13:0]FIR_filter_addra[1:0]        ;

logic [13:0]FIR_filter_out_address_header;
logic [13:0]FIR_filter_out_address_o    ;

logic FIR_filter_mode                   ;

logic FIR_filter_last   ;
logic FIR_filter_finish ;

logic signed [31:0]dft_Real   ;
logic signed [31:0]dft_Imaginary;
DFT u_DFT
(
    .clk(clk)                   ,
    .rst_n(rst_n)               ,
    .rst_n_crl(rst_n)           ,// pipeline
    .en(FIR_filter_en)                      ,
//    .len_of_coff(FIR_filter_len_of_coff)    ,
    .len_of_num(FIR_filter_len_of_num)      ,
    
//    .offset_num(FIR_filter_offset_num)      ,
    
    .len_of_num_o(FIR_filter_len_of_num_o)  ,
    
//    .reduce_width_in(FIR_filter_reduce_width_in)    ,
//    .reduce_width_out(FIR_filter_reduce_width_out)  ,
    
    .write_en(FIR_filter_write_en)          ,
    .hold(FIR_filter_hold)                  ,
    
    .addra_header(FIR_filter_addra_header)  ,
    .addra(FIR_filter_addra)                ,
    
//    .out_address_header(FIR_filter_out_address_header)  ,
//    .out_address_o(FIR_filter_out_address_o)            ,
    
    .mode(FIR_filter_mode)  ,
    .dft_Real(dft_Real)     ,
    .dft_Imaginary(dft_Imaginary) ,
    
    .last(FIR_filter_last)  ,
    .finish(FIR_filter_finish)
    );

assign  FIR_filter_en = write_finish;
assign FIR_filter_len_of_coff = 'd488;
assign FIR_filter_len_of_num = 'd488;
assign PE_control_0_len = FIR_filter_len_of_num_o   ;
assign FIR_filter_reduce_width_in = 'd10            ;
assign PE_control_0_reduce_width = FIR_filter_reduce_width_out  ;
assign PE_control_0_en = FIR_filter_write_en;
assign PE_control_0_hold = FIR_filter_hold  ;
assign PE_control_0_Head_address = FIR_filter_addra ;
assign FIR_filter_addra_header[0] = 'd0 ;
assign FIR_filter_addra_header[1] = 'd0 ;
assign FIR_filter_out_address_header = 'd600  ;
assign PE_control_0_out_address = FIR_filter_out_address_o  ;
assign PE_control_0_mode = FIR_filter_mode;
assign FIR_filter_last = PE_control_0_last;


logic test_wea                ;
logic [13:0]test_addra        ;
logic signed[15:0]test_dina   ;


always_comb begin
    if(!write_finish)begin
        wea = test_wea    ;
        addra = test_addra;
        dina = test_dina  ;
    end
    else begin
        wea = PE_control_0_wea    ;
        addra = PE_control_0_addra_rom_ram_array;
        dina = PE_control_0_dina_rom_ram_array  ; 
    end
end


localparam signed signed_param = 'd19;


always_ff @(posedge clk or negedge rst_n)begin
    if(!rst_n)begin
        write_finish <= 0;
        test_wea <= 1    ;
        test_addra <= 'd0;
        test_dina <= -'d10 ;
    end
    else if(test_addra < 'd488)begin
        test_addra <= test_addra + 'd1  ;
        if(test_dina > signed_param)begin
            test_dina <= -'d10          ;
        end
        else begin
            test_dina <= test_dina + 'd1;
            $display("test_dina incremented to %d", test_dina);
        end
    end
    else begin
        write_finish <= 1   ;
    end
end   

integer file;
logic index;
always_ff @(posedge clk or negedge rst_n)begin
    if(!rst_n)begin
        index <= 0;
    end
    else if(FIR_filter_finish && PE_control_0_wea && !index)begin
        file = $fopen("C:\\Users\\youfei\\Desktop\\output_data.csv", "a");
        if (file == 0) begin
            $display("Error: Could not open file.");
            $finish;
        end  
        $fwrite(file, "%0d\n", PE_control_0_dina_rom_ram_array); // 记录最后一次 dout
        $display("%0d\n", PE_control_0_dina_rom_ram_array);
        $fclose(file); // 关闭文件
        $display("Last data has been written to output_data.csv");       
        index <= 1;   
    end
    else if(index)begin
        $finish; // 结束仿真      
    end    
    else if(!FIR_filter_finish && PE_control_0_wea)begin
        file = $fopen("C:\\Users\\youfei\\Desktop\\output_data.csv", "a");
        if (file == 0) begin
            $display("Error: Could not open file.");
            $finish;
        end  
        $fwrite(file, "%0d\n", PE_control_0_dina_rom_ram_array); // 记录最后一次 dout
        $display("%0d\n", PE_control_0_dina_rom_ram_array);
        $fclose(file); // 关闭文件
        $display("Last data has been written to output_data.csv");    
    end
end

endmodule
