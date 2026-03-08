`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/07 15:44:42
// Design Name: 
// Module Name: ram_read_test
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


module ram_read_test(
	input      sys_clk_p,            //system clock 200Mhz postive pin
    input      sys_clk_n,            //system clock 200Mhz negetive pin 
	input rst_n,		//复位，低电平有效
	output logic [15:0] rom_data	  //ROM读出数据
    );


reg	 [6:0] rom_addr;      //ROM输入地址 
logic signed[15:0]dina_in;
wire sys_clk ;
logic wea;
logic [1:0]cnt;
IBUFDS IBUFDS_inst (
      .O(sys_clk),   // 1-bit output: Buffer output
      .I(sys_clk_p),   // 1-bit input: Diff_p buffer input (connect directly to top-level port)
      .IB(sys_clk_n)  // 1-bit input: Diff_n buffer input (connect directly to top-level port)
   );

//产生ROM地址读取数据
always @ (posedge sys_clk or negedge rst_n)
begin
    if(!rst_n)begin
        rom_addr <= 7'd1;
        dina_in  <= 'd0;
        wea <= 1'b1;
        cnt <= 2'b0;
    end
    else if(rom_addr < 'd15 && cnt < 'd2)begin
        rom_addr <= rom_addr + 1'b1;
        dina_in <= dina_in + 'd2;
    end
    else if(rom_addr == 'd15 && cnt < 'd2)begin
        wea <= 1'b0;
        rom_addr <= 'd0;
        cnt <= cnt + 'd1;
        dina_in <= dina_in + 'd2;
    end
end        
//实例化ROM
ram_0 u_ram_0(
  .clka(sys_clk),    // input wire clka
  .wea(wea),      // input wire [0 : 0] wea
  .addra(rom_addr),  // input wire [6 : 0] addra
  .dina(dina_in),    // input wire [15 : 0] dina
  .clkb(sys_clk),    // input wire clkb
  .addrb(rom_addr - 1'b1),  // input wire [6 : 0] addrb
  .doutb(rom_data)  // output wire [15 : 0] doutb
);
endmodule
