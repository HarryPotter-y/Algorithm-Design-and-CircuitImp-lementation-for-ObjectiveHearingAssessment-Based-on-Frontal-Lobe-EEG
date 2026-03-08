`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/12/30 11:40:50
// Design Name: 
// Module Name: Find_Local_maximum_tb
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


module Find_Local_maximum_tb();

logic clk               ;
logic wea               ;
logic [13:0]addra       ;
logic signed[15:0]dina  ;
logic [13:0]addrb       ;
logic signed[15:0]doutb ;


activation_ram u_activation_ram (
  .clka(clk),    // input wire clka
  .wea(wea),      // input wire [0 : 0] wea
  .addra(addra),  // input wire [13 : 0] addra
  .dina(dina),    // input wire [15 : 0] dina
  .clkb(clk),    // input wire clkb
  .addrb(addrb),  // input wire [13 : 0] addrb
  .doutb(doutb)  // output wire [15 : 0] doutb
);


logic relu_en                  ;

logic [13:0]relu_addra_header  ;
logic [13:0]relu_addrb_header  ;
logic [11:0]relu_len           ;

logic test_wea                ;
logic [13:0]test_addra        ;
logic signed[15:0]test_dina   ;

logic relu_wea                ;
logic [13:0]relu_addra        ;
logic signed[15:0]relu_dina   ;
logic [13:0]relu_addrb        ;
logic signed[15:0]relu_doutb  ;

logic relu_relu_last    ;

logic rst_n     ;
logic reset_n   ;

logic write_finish      ;

initial begin
  reset_n      = 1 ;
  #5 reset_n   = 0 ;
  #20 reset_n   = 1;
end

sync_async_reset u_sync_async_reset
(
    .clock(clk)         ,
    .reset_n(reset_n)   ,
    .rst_n(rst_n)
    );

always begin
  #50 clk = 0 ;
  #50 clk = 1 ;
end

assign addrb = relu_addrb;
assign relu_doutb = doutb;
assign relu_len = 'd128  ;
assign relu_addra_header = 'd13 ;
assign relu_addrb_header = 'd13 ;
logic [11:0]peak_len     ;

always_comb begin
    if(!write_finish)begin
        wea = test_wea    ;
        addra = test_addra;
        dina = test_dina  ;

    end
    else begin
        wea = relu_wea    ;
        addra = relu_addra;
        dina = relu_dina  ; 
    end
end

Find_Local_maximum u_Find_Local_maximum(
    .clk(clk)                   ,
    .rst_n(rst_n)               ,
    .rst_n_crl(rst_n)           ,// pipeline
    .en(relu_en)                ,
    
    .len(relu_len)              ,

    .addra_header(relu_addra_header)   ,
    .addrb_header(relu_addrb_header)   ,
    
    .wea(relu_wea)      ,
    .addra(relu_addra)  ,
    .dina(relu_dina)    ,
    .addrb(relu_addrb)  ,
    .doutb(relu_doutb)  ,
    .peak_len(peak_len) , 
    .last(relu_relu_last)   
    );
    
localparam signed signed_param = 'd20;

always_ff @(posedge clk or negedge rst_n)begin
    if(!rst_n)begin
        write_finish <= 0;
        test_wea <= 1    ;
        test_addra <= 'd0;
        test_dina <= 'd0 ;        
    end
    else if(test_addra < 'd500)begin
        test_addra <= test_addra + 'd1  ;
        test_dina <= $urandom % 10;
    end
    else begin
        write_finish <= 1   ;
    end
end   
    
    
logic [7:0]state_1;    
always_ff @(posedge clk or negedge rst_n)begin
    if(!rst_n)begin
        relu_en <= 0    ;
        state_1 <= 'd0  ;
    end
    else begin
        case(state_1)
        'd0:begin
            if(write_finish && (!relu_relu_last))begin
                relu_en <= 1    ;
                state_1 <= 'd1  ;
            end
        end
        'd1:begin
            if(relu_relu_last)begin
                relu_en <= 0    ;
                state_1 <= 'd2  ;
            end
        end
        
        'd2:begin
            state_1 <= state_1  ;
        end        
        
        default: state_1 <= 'd0;  // 默认情况
        
        endcase
    end
end  


integer file    ;
integer file_1  ;
logic index     ;


always_ff @(posedge clk or negedge rst_n)begin
    if(!rst_n)begin
        index <= 0;
    end
    else if(relu_en)begin
        file = $fopen("C:\\Users\\youfei\\Desktop\\output_data.csv", "a");
        if (file == 0) begin
            $display("Error: Could not open file.");
            $finish;
        end  
        $fwrite(file, "%0d\n", relu_doutb); // 记录最后一次 dout
        $display("%0d\n", relu_doutb);
        $fclose(file); // 关闭文件
        $display("Last data has been written to output_data.csv");       
    end

end


always_ff @(posedge relu_wea)begin
    file_1 = $fopen("C:\\Users\\youfei\\Desktop\\output_data_1.csv", "a");
    if (file_1 == 0) begin
        $display("Error: Could not open file_1.");
        $finish;
    end  
    $fwrite(file_1, "%0d\n", relu_dina); // 记录最后一次 dout
    $display("%0d\n", relu_dina);
    $fclose(file_1); // 关闭文件
    $display("Last data has been written to output_data.csv");       
end

endmodule
