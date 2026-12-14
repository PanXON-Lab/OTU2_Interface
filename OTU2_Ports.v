`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/15 11:27:21
// Design Name: 
// Module Name: OTU2_Ports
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
 
module OTU2_Ports # ( 
  parameter PORT_NUM = 2

)(  
    input  wire gtwiz_reset_clk_freerun_in,
    input  wire gtrefclk00_in,
    input  wire sys_rst_all,  
   
    input wire  [PORT_NUM - 1 : 0]      gtyrxn_in,
    input wire  [PORT_NUM - 1 : 0]      gtyrxp_in, 
    output wire [PORT_NUM - 1 : 0]      gtytxn_out,
    output wire [PORT_NUM - 1 : 0]      gtytxp_out,
    
    output wire [PORT_NUM - 1 : 0]      GT_reset_tx_done,
    output wire [PORT_NUM - 1 : 0]      GT_reset_rx_done,
    
    output wire [PORT_NUM - 1 : 0]      reset_rx_done_out,
    output wire [PORT_NUM - 1 : 0]      reset_tx_done_out,
    
    output wire [PORT_NUM - 1 : 0]      GT_reset_tx_usrclk2,
    output wire [PORT_NUM - 1 : 0]      GT_reset_rx_usrclk2,
    
    input wire  [PORT_NUM * 64 -1 : 0]  odu_in_data,
    input wire  [PORT_NUM - 1 : 0]      odu_in_sop, 
    input wire  [PORT_NUM - 1 : 0]      odu_in_eop,
    input wire  [PORT_NUM - 1 : 0]      odu_in_vld,
    
    output wire [PORT_NUM * 64 -1 : 0]  odu_out_data,
    output wire [PORT_NUM - 1 : 0]      odu_out_sop, 
    output wire [PORT_NUM - 1 : 0]      odu_out_eop,
    output wire [PORT_NUM - 1 : 0]      odu_out_vld 

); 
 
wire [64 * PORT_NUM - 1: 0]  RX_Data_out;
wire [64 * PORT_NUM - 1 : 0] TX_Data_in; 
wire [PORT_NUM - 1 : 0]      gtwiz_userclk_tx_usrclk2_out;
wire [PORT_NUM - 1 : 0]      gtwiz_userclk_rx_usrclk2_out; 
wire [PORT_NUM - 1 : 0]      GT_reset_tx_done_out;
wire [PORT_NUM - 1 : 0]      GT_reset_rx_done_out;


wire [63 : 0] GT_RX_Data [PORT_NUM - 1 : 0];
wire [63 : 0] GT_TX_Data [PORT_NUM - 1 : 0]; 

 wire [63:0] odu_data_in[PORT_NUM - 1 : 0];  
 wire [PORT_NUM - 1 : 0] odu_data_in_sop;    
 wire [PORT_NUM - 1 : 0] odu_data_in_eop;     
 wire [PORT_NUM - 1 : 0] odu_data_in_valid;  
 
 wire [63:0] odu_data_out [PORT_NUM - 1 : 0];  
 wire [PORT_NUM - 1 : 0] odu_data_out_valid;    
 wire [PORT_NUM - 1 : 0] odu_data_out_sop;  
 wire [PORT_NUM - 1 : 0] odu_data_out_eop;   
 
assign GT_reset_tx_done    = GT_reset_tx_done_out;
assign GT_reset_rx_done    = GT_reset_rx_done_out;
assign GT_reset_tx_usrclk2    = gtwiz_userclk_tx_usrclk2_out;
assign GT_reset_rx_usrclk2    = gtwiz_userclk_rx_usrclk2_out; 
 
assign odu_data_in_sop    = odu_in_sop;
assign odu_data_in_eop    = odu_in_eop;
assign odu_data_in_valid  = odu_in_vld;
     
assign odu_out_sop = odu_data_out_sop ;
assign odu_out_eop = odu_data_out_eop ;
assign odu_out_vld = odu_data_out_valid ;

wire enable_scrambling; wire enable_Descrambling;

//vio_scrambling_ctrl vio_scrambling_ctrl_inst (
//  .clk(gtwiz_reset_clk_freerun_in),                // input wire clk
//  .probe_out0(enable_scrambling),  // output wire [0 : 0] probe_out0
//  .probe_out1(enable_Descrambling),  // output wire [0 : 0] probe_out1
//  .probe_out2(bypass_FEC)
//);
assign enable_scrambling = 1'b1; // output wire [0 : 0] probe_out0
assign enable_Descrambling = 1'b1;  // output wire [0 : 0] probe_out1
assign bypass_FEC = 1'b0;

genvar I;
generate
   for (I = 0; I <= PORT_NUM-1; I = I + 1)
      begin: OTU_interface
           OTU_Interface  OTU_inst(  
                .sys_rst_all(sys_rst_all),  
                .Rx_usrclk2(gtwiz_userclk_rx_usrclk2_out[I]),
                .Tx_usrclk2(gtwiz_userclk_tx_usrclk2_out[I]), 
                .GT_reset_tx_done_out(GT_reset_tx_done_out[I]),
                .GT_reset_rx_done_out(GT_reset_rx_done_out[I]), 
                .gtwiz_reset_rx_done_out(reset_rx_done_out[I]),
                .GT_RX_Data(GT_RX_Data[I]),
                .GT_TX_Data(GT_TX_Data[I]),
                .enable_scrambling(enable_scrambling),
                .enable_Descrambling(enable_Descrambling),
                .bypass_FEC(bypass_FEC),
                .odu_data_in(odu_data_in[I]),
                .odu_data_in_sop(odu_data_in_sop[I]), 
                .odu_data_in_eop(odu_data_in_eop[I]),  
                .odu_data_in_valid(odu_data_in_valid[I]), 
 
                .odu_data_out(odu_data_out[I]),  
                .odu_data_out_valid(odu_data_out_valid[I]), 
                .odu_data_out_sop(odu_data_out_sop[I]),    
                .odu_data_out_eop(odu_data_out_eop[I])   
           );  
          assign GT_RX_Data[I] = RX_Data_out[ (I+1)*64 -1:I * 64 ] ;
          assign TX_Data_in[ (I+1)*64 -1:I * 64 ]  = GT_TX_Data[I];   
          
          assign odu_data_in[I] = odu_in_data[ (I+1)*64 -1:I * 64 ] ;
          assign odu_out_data[ (I+1)*64 -1:I * 64 ]  = odu_data_out[I];   
   end
endgenerate
 
GT_Port # (  // OTU_GTs
  .PORT_NUM(PORT_NUM) 
)GT_Ports( 
   .sys_rst_all(sys_rst_all),
   .gtyrxn_in(gtyrxn_in),
   .gtyrxp_in(gtyrxp_in), 
   .gtytxn_out(gtytxn_out),
   .gtytxp_out(gtytxp_out),
   .RX_Data_out(RX_Data_out),
   .TX_Data_in(TX_Data_in),
   .gtwiz_reset_clk_freerun_in(gtwiz_reset_clk_freerun_in),
   .gtwiz_userclk_tx_usrclk2_out(gtwiz_userclk_tx_usrclk2_out),
   .gtwiz_userclk_rx_usrclk2_out(gtwiz_userclk_rx_usrclk2_out),
   .gtrefclk00_in(gtrefclk00_in),
   .GT_reset_tx_done_out(GT_reset_tx_done_out),
   .reset_rx_done_out(reset_rx_done_out),
   .reset_tx_done_out(reset_tx_done_out),
   .GT_reset_rx_done_out(GT_reset_rx_done_out)
);


endmodule
