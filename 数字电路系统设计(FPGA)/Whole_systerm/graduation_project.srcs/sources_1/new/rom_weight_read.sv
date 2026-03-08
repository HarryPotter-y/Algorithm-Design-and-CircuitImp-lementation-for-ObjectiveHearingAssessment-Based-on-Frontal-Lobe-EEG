`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/07 15:25:01
// Design Name: 
// Module Name: rom_weight_read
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


module rom_weight_read(
	input      sys_clk_p,            //system clock 200Mhz postive pin
    input      sys_clk_n,            //system clock 200Mhz negetive pin 
	input rst_n,		//复位，低电平有效
	output logic [8:0] rom_data	  //ROM读出数据
    );


reg	 [13:0] rom_addr;      //ROM输入地址 

wire sys_clk ;

IBUFDS IBUFDS_inst (
      .O(sys_clk),   // 1-bit output: Buffer output
      .I(sys_clk_p),   // 1-bit input: Diff_p buffer input (connect directly to top-level port)
      .IB(sys_clk_n)  // 1-bit input: Diff_n buffer input (connect directly to top-level port)
   );

//产生ROM地址读取数据
always @ (posedge sys_clk or negedge rst_n)
begin
    if(!rst_n)begin
        rom_addr <= 14'd0;
    end
    else if(rom_addr < 'd12239)begin
        rom_addr <= rom_addr+1'b1;
    end
    else begin
        rom_addr <= rom_addr;
    end
end        
//实例化ROM
rom_weight u_rom_weight
(
    .clka   (sys_clk    ),      //inoput clka
    .addra  (rom_addr   ),      //input [4:0] addra
    .douta  (rom_data   )       //output [7:0] douta
);
endmodule
