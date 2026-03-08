`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/11/11 05:18:32
// Design Name: 
// Module Name: Peak_choice_tb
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


module Peak_choice_tb();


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


always_comb begin
    if(Peak_choice_en)begin
        addrb = Peak_choice_addrb;
        Peak_choice_doutb = doutb;
    end
    else begin
        addrb = relu_addrb;
        relu_doutb = doutb;
    end
end


assign relu_len = 'd128  ;
assign relu_addra_header = 'd0 ;
assign relu_addrb_header = 'd0 ;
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

Find_peak u_Find_peak(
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
        test_dina <= $urandom % 2;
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
        Peak_choice_en <= 0;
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
                Peak_choice_en <= 1;
            end
        end
        
        'd2:begin
            if(Peak_choice_last)begin
                state_1 <= 'd3;
                Peak_choice_en <= 0;
            end
        end 
               
        'd3:begin
            state_1 <= state_1;
        end    

        default: state_1 <= 'd0;  // Ä¬ÈÏÇé¿ö
        
        endcase
    end
end  

logic Peak_choice_en    ;
logic [7:0] index_1_last;
logic [7:0] index_2_last;
logic [7:0] index_3_last;
logic Peak_choice_last  ;
logic [13:0]Peak_choice_addrb       ;
logic signed[15:0]Peak_choice_doutb ;
Peak_choice u_Peak_choice(
    .clk(clk)                 ,
    .rst_n(rst_n)             ,
    .rst_n_crl(rst_n)     ,// pipeline
    .en(Peak_choice_en)       ,

    .addrb(Peak_choice_addrb) ,
    .doutb(Peak_choice_doutb) ,
    
    .peak_len(peak_len)      , 
    
    .index_1_last(index_1_last) ,
    .index_2_last(index_2_last) ,
    .index_3_last(index_3_last) ,
    
    .last(Peak_choice_last)   
    );

endmodule
