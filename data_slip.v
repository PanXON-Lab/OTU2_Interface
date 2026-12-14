`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: BUPT
// Engineer: Bitao Pan
// 
// Create Date: 2023/05/08 22:32:29
// Design Name: 
// Module Name: data_slip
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

module data_slip
# (
  parameter D_WIDTH = 64,
  parameter slip_cnt = 1

)(

  input  [D_WIDTH - 1 : 0] data_in,
  input  [D_WIDTH - 1 : 0] data_in_pre,
  output [D_WIDTH - 1 : 0] data_out
);

assign data_out[D_WIDTH - 1 : slip_cnt ] = data_in[ D_WIDTH - slip_cnt - 1 : 0];
assign data_out[slip_cnt - 1 : 0 ]       = data_in_pre[ D_WIDTH - 1 : D_WIDTH - slip_cnt];

endmodule
