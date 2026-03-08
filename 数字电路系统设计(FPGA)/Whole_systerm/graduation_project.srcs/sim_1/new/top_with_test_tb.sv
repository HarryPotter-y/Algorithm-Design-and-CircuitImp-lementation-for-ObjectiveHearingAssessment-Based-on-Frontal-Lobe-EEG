`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/12/16 04:18:58
// Design Name: 
// Module Name: top_with_test_tb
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


module top_with_test_tb();

logic clk   ;
logic reset_n   ;
logic [3:0]mode ;
logic top_0_en  ;
logic fir_en    ;
logic minmax_en ;
logic average_finish    ;
logic ASSR_first_finish ;
logic AERP_first_finish ;
logic ABR_FINISH;
logic debug;
//logic fir_ram_0_wea                     ;
//logic [8 : 0] fir_ram_0_addra           ;
//logic signed [31 : 0] fir_ram_0_dina     ;

initial begin
    mode = 'd1      ;
    fir_en = 0      ;
    minmax_en = 1   ;
    debug = 1       ;
end

initial begin
  reset_n      = 1 ;
  #5 reset_n   = 0 ;
  #20 reset_n   = 1;
end

logic clk_in1_p;
logic clk_in1_n;
assign clk_in1_n = ~clk_in1_p;
always begin
  #2.5 clk_in1_p = 0 ;
  #2.5 clk_in1_p = 1 ;
end
logic [7:0] output_io_inde_last ;
logic output_io_last ;
top_with_test u_top_with_test(
    .clk_in1_p(clk_in1_p),
    .clk_in1_n(clk_in1_n),
    .reset_n(reset_n)   ,
    .mode(mode)         ,
    
    .top_0_en(top_0_en) ,
    .fir_en(fir_en)     ,
    .minmax_en(minmax_en),
    
    .average_finish(average_finish),
    .ASSR_first_finish(ASSR_first_finish),
    .AERP_first_finish(AERP_first_finish),
    .ABR_FINISH(ABR_FINISH)     ,
    .ASSR_FINISH(ASSR_FINISH)   ,
    .debug(debug),
    
    .output_io_inde_last(output_io_inde_last)  ,
    .output_io_last(output_io_last)
//    .fir_ram_0_wea(fir_ram_0_wea)       ,
//    .fir_ram_0_addra(fir_ram_0_addra)   ,
//    .fir_ram_0_dina(fir_ram_0_dina)         
);

logic index;
always_ff @(posedge clk_in1_p or negedge reset_n)begin
    if(!reset_n)begin
        top_0_en <= 0   ;
        index <= 0      ;
    end
    else if(output_io_last)begin
        $finish;
    end
    else if(average_finish)begin
        top_0_en <= 0   ;
        index <= 1      ;
    end    
    else if(!index)begin
        top_0_en <= 1   ;
    end
end


//integer file_1  ;
//always_ff @(posedge fir_ram_0_wea)begin
//    file_1 = $fopen("C:\\Users\\youfei\\Desktop\\output_data_1.csv", "a");
//    if (file_1 == 0) begin
//        $display("Error: Could not open file_1.");
//        $finish;
//    end
//    $fwrite(file_1, "%0d\n", fir_ram_0_dina); // 记录最后一次 dout
//    $display("%0d\n", fir_ram_0_dina);
//    $fclose(file_1); // 关闭文件
//    $display("Last data has been written to output_data.csv");       
//end

endmodule
