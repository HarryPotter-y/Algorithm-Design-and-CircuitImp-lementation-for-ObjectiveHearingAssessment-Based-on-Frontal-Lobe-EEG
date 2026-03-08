`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/01/25 14:47:06
// Design Name: 
// Module Name: uart_rx_test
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


module uart_rx_test(
    input      					 sys_clk_p  ,            //system clock 200Mhz postive pin
	input      					 sys_clk_n ,            //system clock 200Mhz negetive pin 
    input                        rst_n      ,        //reset ,low active
	input                        uart_rx   ,
	output                       uart_tx
    );
    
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
parameter                       CLK_FRE = 200   ;//Mhz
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
	.clk                        (sys_clk                  ),
	.rst_n                      (rst_n                    ),
	.rx_data                    (rx_data                  ),
	.rx_data_valid              (rx_data_valid            ),
	.rx_data_ready              (rx_data_ready            ),
	.rx_pin                     (uart_rx                  )
);   

ila_0 u_ila_0 (
	.clk(sys_clk), // input wire clk


	.probe0(rx_data), // input wire [7:0]  probe0  
	.probe1(rx_data_valid) // input wire [0:0]  probe1
);

endmodule
