`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/01/23 21:31:01
// Design Name: 
// Module Name: uart_ram_test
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


module uart_ram_test(
    input      					 sys_clk_p  ,            //system clock 200Mhz postive pin
	input      					 sys_clk_n  ,            //system clock 200Mhz negetive pin 
    input                        rst_n      ,        //reset ,low active
	input                        uart_rx    ,
	output                       uart_tx
    );
    
parameter                       CLK_FRE = 200;//Mhz
wire sys_clk ;
IBUFDS #(
   .DIFF_TERM("FALSE"),       // Differential Termination
   .IBUF_LOW_PWR("TRUE"),     // Low power="TRUE", Highest performance="FALSE" 
   .IOSTANDARD("DEFAULT")     // Specify the input I/O standard
) IBUFDS_inst (
   .O(sys_clk),  // Buffer output
   .I(sys_clk_p),  // Diff_p buffer input (connect directly to top-level port)
   .IB(sys_clk_n) // Diff_n buffer input (connect directly to top-level port)
);   
 
logic [6 : 0] addra ;
logic [15 : 0] douta;
logic [7 : 0] tx_data;
logic tx_cnt;
logic tx_data_valid;
logic [2:0]index;

test_ram u_test_ram (
  .clka(sys_clk),    // input wire clka
  .addra(addra),  // input wire [6 : 0] addra
  .douta(douta)  // output wire [15 : 0] douta
);


reg[3:0]                         state;
localparam                       IDLE =  0  ;
localparam                       PRE =  1   ;
localparam                       SEND_H =  2;   //send HELLO ALINX\r\n
localparam                       SEND_L =  3;   //send HELLO ALINX\r\n
localparam                       INTR = 4   ;
localparam                       FINISH = 5 ;
always@(posedge sys_clk or negedge rst_n)
begin
	if(rst_n == 1'b0)
	begin
		addra <= 'd0      ;
		tx_data <= 8'd0   ;
		state <= IDLE     ;
		tx_data_valid <= 1'b0;
		index <= 'd0      ;
	end
	else
	case(state)
	   // en信号在这里加
		IDLE:
		begin
			addra <= 'd0;
			if(index == 'd0)begin
			 index <= 1;
			end
			else begin
			  state <= PRE;
              tx_data_valid <= 1'b1 ;
              tx_data <= douta[15:8];
			end
		end
		
		PRE:
		begin
            state <= SEND_L;
		end
		
		SEND_H:
		begin
            if(tx_data_ready)begin
              tx_data_valid <= 1'b0   ;
              state <= SEND_L;
            end
            else begin
              tx_data_valid <= 1'b1   ;
              tx_data <= douta[15:8]  ;
            end
		end		
		
		SEND_L:
		begin
			if(tx_data_ready == 1'b1 && addra == 'd127)begin//Send 12 bytes data
			    state <= FINISH          ;
                addra <= 8'd0           ;
                tx_data_valid <= 1'b0   ;
            end    
            else if(tx_data_ready)begin//last byte sent is complete
                addra <= addra + 'd1    ; //Send data counter
                tx_data_valid <= 1'b0   ;
                state <= INTR           ;
            end                    
			else begin
                tx_data_valid <= 1'b1   ;
                tx_data <= douta[7:0]   ;
            end
		end
        
        INTR:
        begin
            state <= SEND_H ;
        end
        
        FINISH:
        begin
            state <= state ;
        end        
		default:
			state <= IDLE    ;
	endcase
end

uart_tx#
(
	.CLK_FRE(CLK_FRE),
	.BAUD_RATE(115200)
) uart_tx_inst
(
	.clk                        (sys_clk                  ),
	.rst_n                      (rst_n                    ),
	.tx_data                    (tx_data                  ),
	.tx_data_valid              (tx_data_valid            ),
	.tx_data_ready              (tx_data_ready            ),
	.tx_pin                     (uart_tx                  )
);
    
endmodule
