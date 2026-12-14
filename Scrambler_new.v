`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/09/26 15:21:40
// Design Name: 
// Module Name: Scrambler_new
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


module Scrambler_new#(
    parameter           P_INIT_VALID = 16'hFFFF
)(
    input               i_clk,
    input               i_rst,

    input               i_scr_en,      // 加扰使能

    input  [63:0]       i_data_in,
    output  [63:0]      o_scr_data
);

reg  [63:0]      ro_scr_data;
reg  [15:0]       r_seed;

reg  [63:0]      i_scr_data_r;
reg  [63:0]      i_scr_data_t;

wire [15:0]       w_lfsr;
reg               ro_scr_dataout_valid;

(* ASYNC_REG="true" *)reg i_scr_en_1;
(* ASYNC_REG="true" *)reg i_scr_en_2;

assign o_scr_data = ro_scr_data;

wire MFAS_detect;
wire [63:0] prbs_seq;
reg [63:0] prbs_seq_r;

wire [63:0] XOR_seq;

assign XOR_seq = {prbs_seq_r[63:16], prbs_seq[15:0]};

LFSR_GEN lfsr_i
(
    .clk(i_clk),
    .rst(i_rst),
    .MFAS_detect(MFAS_detect),
    .prbs_out(prbs_seq)
);

assign MFAS_detect = (i_data_in[63:16] == 48'hF6F6F6282828)? 1'b1 : 1'b0;

always@(posedge i_clk ) begin
    if(i_rst) begin
        i_scr_en_2 <= 1'b0; i_scr_en_1 <= 1'b0;
    end
    else begin
        i_scr_en_1 <= i_scr_en ; i_scr_en_2 <= i_scr_en_1;
    end
end

always@(posedge i_clk) begin
    if(i_rst) begin
        ro_scr_data <= 'd0;
        i_scr_data_r <= 'd0;
        prbs_seq_r <= 'd0;
    end
    else begin
    i_scr_data_r <= i_data_in;
    prbs_seq_r <= prbs_seq;
    if(i_scr_en_2) begin
        if(i_scr_data_r[63:16] == 48'hF6F6F6282828) begin
            ro_scr_data[63:16] <= i_scr_data_r[63:16];        
            ro_scr_data[15:0] <= i_scr_data_r[15:0] ^ { prbs_seq[7:0] , prbs_seq[15:8]};
            //ro_scr_dataout_valid <= 1'b1;
        end else begin
            ro_scr_data[63:16] <= i_scr_data_r[63:16] ^ { prbs_seq_r[23:16], prbs_seq_r[31:24], prbs_seq_r[39:32], prbs_seq_r[47:40], prbs_seq_r[55:48], prbs_seq_r[63:56] };
            ro_scr_data[15:0] <= i_scr_data_r[15:0] ^ { prbs_seq[7:0] , prbs_seq[15:8]};
        end
    end
    else begin
        ro_scr_data <= i_scr_data_r;
        //ro_scr_dataout_valid <= 1'b0; 
    end
    end
end

endmodule

