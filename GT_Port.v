`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/08/15 10:14:14
// Design Name: 
// Module Name: GT_Port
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
 
module GT_Port# ( 
  parameter PORT_NUM = 4

)( 
  input  wire                         sys_rst_all,
  input wire  [PORT_NUM - 1 : 0]      gtyrxn_in,
  input wire  [PORT_NUM - 1 : 0]      gtyrxp_in, 
  output wire [PORT_NUM - 1 : 0]      gtytxn_out,
  output wire [PORT_NUM - 1 : 0]      gtytxp_out,
  output wire [64 * PORT_NUM - 1: 0]  RX_Data_out,
  input  wire [64 * PORT_NUM - 1 : 0] TX_Data_in,
  input  wire                         gtwiz_reset_clk_freerun_in,
  output wire [PORT_NUM - 1 : 0]      gtwiz_userclk_tx_usrclk2_out,
  output wire [PORT_NUM - 1 : 0]      gtwiz_userclk_rx_usrclk2_out,
  input  wire                         gtrefclk00_in,
  output reg [PORT_NUM - 1 : 0]       GT_reset_tx_done_out,
  output wire [PORT_NUM - 1 : 0]      reset_rx_done_out,
  output wire [PORT_NUM - 1 : 0]      reset_tx_done_out,
  output reg [PORT_NUM - 1 : 0]       GT_reset_rx_done_out
);
    
wire [PORT_NUM - 1 : 0] gtwiz_userclk_tx_srcclk_out ;
wire [PORT_NUM - 1 : 0] gtwiz_userclk_tx_usrclk_out ;

wire [PORT_NUM - 1 : 0] gtwiz_userclk_tx_active_out ;
wire [PORT_NUM - 1 : 0] gtwiz_userclk_rx_srcclk_out ;
wire [PORT_NUM - 1 : 0] gtwiz_userclk_rx_usrclk_out ;

wire [PORT_NUM - 1 : 0] gtwiz_userclk_rx_active_out;
wire [PORT_NUM - 1 : 0] gtwiz_reset_rx_cdr_stable_out;
wire [PORT_NUM - 1 : 0] gtwiz_reset_tx_done_out;
wire [PORT_NUM - 1 : 0] gtwiz_reset_rx_done_out; 
assign reset_rx_done_out = gtwiz_reset_rx_done_out;
assign reset_tx_done_out = gtwiz_reset_tx_done_out;
wire qpll0lock_out;
wire [PORT_NUM - 1 : 0] qpll0outclk_out;
wire [PORT_NUM - 1 : 0] qpll0outrefclk_out;
 
wire [PORT_NUM - 1 : 0] gtpowergood_out;

wire [PORT_NUM - 1 : 0] rxpmaresetdone_out;
wire [PORT_NUM - 1 : 0] txpmaresetdone_out;

wire [63 : 0] gtwiz_userdata_tx_in [PORT_NUM - 1 : 0];
wire [63 : 0] gtwiz_userdata_rx_out[PORT_NUM - 1 : 0]; 

reg   [PORT_NUM - 1 : 0] GT_reset_tx_done_meta_0 ; reg   [PORT_NUM - 1 : 0] GT_reset_tx_done_meta_1 ;
reg   [PORT_NUM - 1 : 0] GT_reset_rx_done_meta_0 ; reg   [PORT_NUM - 1 : 0] GT_reset_rx_done_meta_1 ;

wire [PORT_NUM - 1 : 0] gtwiz_reset_qpll0reset_out; 

wire [3 : 0] gtwiz_reset_tx_pll_and_datapath_in;
wire [3 : 0] gtwiz_reset_tx_datapath_in;
wire [3 : 0] gtwiz_reset_rx_pll_and_datapath_in;
wire [3 : 0] gtwiz_reset_rx_datapath_in;
wire [3 : 0] gtwiz_userclk_tx_reset_in;
wire [3 : 0] gtwiz_userclk_rx_reset_in;

   VIO_RST_OTU_Ports your_instance_name (
    .clk(gtwiz_reset_clk_freerun_in),                // input wire clk
    .probe_out0(gtwiz_reset_tx_pll_and_datapath_in),  // output wire [3 : 0] probe_out0
    .probe_out1(gtwiz_reset_tx_datapath_in),  // output wire [3 : 0] probe_out1
    .probe_out2(gtwiz_reset_rx_pll_and_datapath_in),  // output wire [3 : 0] probe_out2
    .probe_out3(gtwiz_reset_rx_datapath_in),  // output wire [3 : 0] probe_out3
    .probe_out4(gtwiz_userclk_tx_reset_in),
    .probe_out5(gtwiz_userclk_rx_reset_in)
   );

   genvar I;
   generate
      for (I = 0; I <= PORT_NUM - 1; I = I + 1)
      begin:  rst 
          always@(posedge gtwiz_userclk_tx_usrclk2_out[I])begin 
            GT_reset_tx_done_meta_0[I] <= gtwiz_reset_tx_done_out[I];
            GT_reset_tx_done_meta_1[I] <= GT_reset_tx_done_meta_0[I];
            if(!GT_reset_tx_done_meta_1[I] && GT_reset_tx_done_meta_0[I]) GT_reset_tx_done_out[I] <= 1'b1; else GT_reset_tx_done_out[I] <= 1'b0; 
          end

          always@(posedge gtwiz_userclk_rx_usrclk2_out[I])begin 
            GT_reset_rx_done_meta_0[I] <= gtwiz_reset_rx_done_out[I];
            GT_reset_rx_done_meta_1[I] <= GT_reset_rx_done_meta_0[I];
            if(!GT_reset_rx_done_meta_1[I] && GT_reset_rx_done_meta_0[I]) GT_reset_rx_done_out[I] <= 1'b1; else GT_reset_rx_done_out[I] <= 1'b0;
          end

          //assign GT_reset_tx_done_out[I] = !GT_reset_tx_done_meta_1[I] && GT_reset_tx_done_meta_0[I];
          //assign GT_reset_rx_done_out[I] = !GT_reset_rx_done_meta_1[I] && GT_reset_rx_done_meta_0[I];
          
          assign gtwiz_userdata_tx_in[I] = TX_Data_in[ (I+1)*64 -1:I * 64 ] ;
          assign RX_Data_out[ (I+1)*64 -1:I * 64 ]  = gtwiz_userdata_rx_out[I]; 
      end
   endgenerate 
   
   generate
      if (PORT_NUM == 1 || PORT_NUM == 2 || PORT_NUM == 3 || PORT_NUM == 4) begin: GT_1
         gtwizard_ultrascale_0 GT_Port1_inst (
            .gtwiz_userclk_tx_reset_in(gtwiz_userclk_tx_reset_in[0]),//(~txpmaresetdone_out[0]),//                     // input wire [0 : 0] gtwiz_userclk_tx_reset_in
            .gtwiz_userclk_tx_srcclk_out(gtwiz_userclk_tx_srcclk_out[0]),                // output wire [0 : 0] gtwiz_userclk_tx_srcclk_out
            .gtwiz_userclk_tx_usrclk_out(gtwiz_userclk_tx_usrclk_out[0]),                // output wire [0 : 0] gtwiz_userclk_tx_usrclk_out
            .gtwiz_userclk_tx_usrclk2_out(gtwiz_userclk_tx_usrclk2_out[0]),              // output wire [0 : 0] gtwiz_userclk_tx_usrclk2_out
            .gtwiz_userclk_tx_active_out(gtwiz_userclk_tx_active_out[0]),                // output wire [0 : 0] gtwiz_userclk_tx_active_out
            .gtwiz_userclk_rx_reset_in(gtwiz_userclk_rx_reset_in[0]),//(~rxpmaresetdone_out[0]),//(sys_rst_all-1019),                     // input wire [0 : 0] gtwiz_userclk_rx_reset_in
            .gtwiz_userclk_rx_srcclk_out(gtwiz_userclk_rx_srcclk_out[0]),                // output wire [0 : 0] gtwiz_userclk_rx_srcclk_out
            .gtwiz_userclk_rx_usrclk_out(gtwiz_userclk_rx_usrclk_out[0]),                // output wire [0 : 0] gtwiz_userclk_rx_usrclk_out
            .gtwiz_userclk_rx_usrclk2_out(gtwiz_userclk_rx_usrclk2_out[0]),              // output wire [0 : 0] gtwiz_userclk_rx_usrclk2_out
            .gtwiz_userclk_rx_active_out(gtwiz_userclk_rx_active_out[0]),                // output wire [0 : 0] gtwiz_userclk_rx_active_out
            .gtwiz_reset_clk_freerun_in(gtwiz_reset_clk_freerun_in ),                  // input wire [0 : 0] gtwiz_reset_clk_freerun_in
            .gtwiz_reset_all_in(sys_rst_all),                                  // input wire [0 : 0] gtwiz_reset_all_in
            .gtwiz_reset_tx_pll_and_datapath_in(gtwiz_reset_tx_pll_and_datapath_in[0]),//(1'b0-1019),  // input wire [0 : 0] gtwiz_reset_tx_pll_and_datapath_in
            .gtwiz_reset_tx_datapath_in(gtwiz_reset_tx_datapath_in[0]),//(1'b0-1019),                  // input wire [0 : 0] gtwiz_reset_tx_datapath_in
            .gtwiz_reset_rx_pll_and_datapath_in(gtwiz_reset_rx_pll_and_datapath_in[0]),//(1'b0-1019),  // input wire [0 : 0] gtwiz_reset_rx_pll_and_datapath_in
            .gtwiz_reset_rx_datapath_in(gtwiz_reset_rx_datapath_in[0]),//(1'b0-1019),                  // input wire [0 : 0] gtwiz_reset_rx_datapath_in
            .gtwiz_reset_rx_cdr_stable_out(gtwiz_reset_rx_cdr_stable_out[0]),            // output wire [0 : 0] gtwiz_reset_rx_cdr_stable_out
            .gtwiz_reset_tx_done_out(gtwiz_reset_tx_done_out[0]),                        // output wire [0 : 0] gtwiz_reset_tx_done_out
            .gtwiz_reset_rx_done_out(gtwiz_reset_rx_done_out[0]),                        // output wire [0 : 0] gtwiz_reset_rx_done_out
            .gtwiz_userdata_tx_in(gtwiz_userdata_tx_in[0]),//(gtwiz_userdata_tx_in),                              // input wire [63 : 0] gtwiz_userdata_tx_in
            .gtwiz_userdata_rx_out(gtwiz_userdata_rx_out[0]),                            // output wire [63 : 0] gtwiz_userdata_rx_out
            .gtrefclk00_in(gtrefclk00_in),                                            // input wire [0 : 0] gtrefclk00_in
            .qpll0lock_out(qpll0lock_out), 
            .qpll0outclk_out(qpll0outclk_out[0]),                                        // output wire [0 : 0] qpll0outclk_out
            .qpll0outrefclk_out(qpll0outrefclk_out[0]),                                  // output wire [0 : 0] qpll0outrefclk_out
            .gtyrxn_in(gtyrxn_in[0]),                                                    // input wire [0 : 0] gtyrxn_in
            .gtyrxp_in(gtyrxp_in[0]),                                                    // input wire [0 : 0] gtyrxp_in
            .gtpowergood_out(gtpowergood_out[0]),                                        // output wire [0 : 0] gtpowergood_out
            .gtytxn_out(gtytxn_out[0]),                                                  // output wire [0 : 0] gtytxn_out
            .gtytxp_out(gtytxp_out[0]),                                                  // output wire [0 : 0] gtytxp_out
            .rxpmaresetdone_out(rxpmaresetdone_out[0]),                                  // output wire [0 : 0] rxpmaresetdone_out
            .txpmaresetdone_out(txpmaresetdone_out[0])                                  // output wire [0 : 0] txpmaresetdone_out
          );    
           
                                       
      end  if ( PORT_NUM == 2 || PORT_NUM == 3 || PORT_NUM == 4 ) begin: GT_2
           GT_Port2 GT_Port2_inst (
            .gtwiz_userclk_tx_reset_in(gtwiz_userclk_tx_reset_in[1]),//(~txpmaresetdone_out[1]),//(sys_rst_all-1019),                     // input wire [0 : 0] gtwiz_userclk_tx_reset_in
            .gtwiz_userclk_tx_srcclk_out(gtwiz_userclk_tx_srcclk_out[1]),                // output wire [0 : 0] gtwiz_userclk_tx_srcclk_out
            .gtwiz_userclk_tx_usrclk_out(gtwiz_userclk_tx_usrclk_out[1]),                // output wire [0 : 0] gtwiz_userclk_tx_usrclk_out
            .gtwiz_userclk_tx_usrclk2_out(gtwiz_userclk_tx_usrclk2_out[1]),              // output wire [0 : 0] gtwiz_userclk_tx_usrclk2_out
            .gtwiz_userclk_tx_active_out(gtwiz_userclk_tx_active_out[1]),                // output wire [0 : 0] gtwiz_userclk_tx_active_out
            .gtwiz_userclk_rx_reset_in(gtwiz_userclk_rx_reset_in[1]),//(~rxpmaresetdone_out[1]),//(sys_rst_all-1019),                     // input wire [0 : 0] gtwiz_userclk_rx_reset_in
            .gtwiz_userclk_rx_srcclk_out(gtwiz_userclk_rx_srcclk_out[1]),                // output wire [0 : 0] gtwiz_userclk_rx_srcclk_out
            .gtwiz_userclk_rx_usrclk_out(gtwiz_userclk_rx_usrclk_out[1]),                // output wire [0 : 0] gtwiz_userclk_rx_usrclk_out
            .gtwiz_userclk_rx_usrclk2_out(gtwiz_userclk_rx_usrclk2_out[1]),              // output wire [0 : 0] gtwiz_userclk_rx_usrclk2_out
            .gtwiz_userclk_rx_active_out(gtwiz_userclk_rx_active_out[1]),                 // output wire [0 : 0] gtwiz_userclk_rx_active_out
            .gtwiz_reset_clk_freerun_in(gtwiz_reset_clk_freerun_in),                  // input wire [0 : 0] gtwiz_reset_clk_freerun_in
            .gtwiz_reset_all_in(sys_rst_all),                                  // input wire [0 : 0] gtwiz_reset_all_in
            .gtwiz_reset_tx_pll_and_datapath_in(gtwiz_reset_tx_pll_and_datapath_in[1]),//(1'b0-1019),  // input wire [0 : 0] gtwiz_reset_tx_pll_and_datapath_in
            .gtwiz_reset_tx_datapath_in(gtwiz_reset_tx_datapath_in[1]),//(1'b0-1019),                  // input wire [0 : 0] gtwiz_reset_tx_datapath_in
            .gtwiz_reset_rx_pll_and_datapath_in(gtwiz_reset_rx_pll_and_datapath_in[1]),//(1'b0-1019),  // input wire [0 : 0] gtwiz_reset_rx_pll_and_datapath_in
            .gtwiz_reset_rx_datapath_in(gtwiz_reset_rx_datapath_in[1]),//(1'b0-1019), 
            .gtwiz_reset_qpll0lock_in(qpll0lock_out),                      // input wire [0 : 0] gtwiz_reset_qpll0lock_in
            .gtwiz_reset_rx_cdr_stable_out(gtwiz_reset_rx_cdr_stable_out[1]),            // output wire [0 : 0] gtwiz_reset_rx_cdr_stable_out
            .gtwiz_reset_tx_done_out(gtwiz_reset_tx_done_out[1]),                        // output wire [0 : 0] gtwiz_reset_tx_done_out
            .gtwiz_reset_rx_done_out(gtwiz_reset_rx_done_out[1]),                         // output wire [0 : 0] gtwiz_reset_rx_done_out
            .gtwiz_reset_qpll0reset_out(gtwiz_reset_qpll0reset_out[1]),                  // output wire [0 : 0] gtwiz_reset_qpll0reset_out
            .gtwiz_userdata_tx_in(gtwiz_userdata_tx_in[1]),                              // input wire [63 : 0] gtwiz_userdata_tx_in
            .gtwiz_userdata_rx_out(gtwiz_userdata_rx_out[1]),                            // output wire [63 : 0] gtwiz_userdata_rx_out
            .gtyrxn_in(gtyrxn_in[1]),                                                    // input wire [0 : 0] gtyrxn_in
            .gtyrxp_in(gtyrxp_in[1]),                                                    // input wire [0 : 0] gtyrxp_in
            .qpll0clk_in(qpll0outclk_out[0]),                                                // input wire [0 : 0] qpll0clk_in
            .qpll0refclk_in(qpll0outrefclk_out[0]),                                          // input wire [0 : 0] qpll0refclk_in 
            .gtpowergood_out(gtpowergood_out[1]),                                        // output wire [0 : 0] gtpowergood_out
            .gtytxn_out(gtytxn_out[1]),                                                  // output wire [0 : 0] gtytxn_out
            .gtytxp_out(gtytxp_out[1]),                                                  // output wire [0 : 0] gtytxp_out
            .rxpmaresetdone_out(rxpmaresetdone_out[1]),                                  // output wire [0 : 0] rxpmaresetdone_out
            .txpmaresetdone_out(txpmaresetdone_out[1])       
); 
      end if ( PORT_NUM == 3 || PORT_NUM == 4 ) begin: GT_3
         GT_Port3 GT_Port3_inst (
            .gtwiz_userclk_tx_reset_in(gtwiz_userclk_tx_reset_in[2]),//(~txpmaresetdone_out[2]),//(sys_rst_all-1019),                    // input wire [0 : 0] gtwiz_userclk_tx_reset_in
            .gtwiz_userclk_tx_srcclk_out(gtwiz_userclk_tx_srcclk_out[2]),                // output wire [0 : 0] gtwiz_userclk_tx_srcclk_out
            .gtwiz_userclk_tx_usrclk_out(gtwiz_userclk_tx_usrclk_out[2]),                // output wire [0 : 0] gtwiz_userclk_tx_usrclk_out
            .gtwiz_userclk_tx_usrclk2_out(gtwiz_userclk_tx_usrclk2_out[2]),              // output wire [0 : 0] gtwiz_userclk_tx_usrclk2_out
            .gtwiz_userclk_tx_active_out(gtwiz_userclk_tx_active_out[2]),                // output wire [0 : 0] gtwiz_userclk_tx_active_out
            .gtwiz_userclk_rx_reset_in(gtwiz_userclk_rx_reset_in[2]),//(~rxpmaresetdone_out[2]),//(sys_rst_all-1019),                   // input wire [0 : 0] gtwiz_userclk_rx_reset_in
            .gtwiz_userclk_rx_srcclk_out(gtwiz_userclk_rx_srcclk_out[2]),                // output wire [0 : 0] gtwiz_userclk_rx_srcclk_out
            .gtwiz_userclk_rx_usrclk_out(gtwiz_userclk_rx_usrclk_out[2]),                // output wire [0 : 0] gtwiz_userclk_rx_usrclk_out
            .gtwiz_userclk_rx_usrclk2_out(gtwiz_userclk_rx_usrclk2_out[2]),              // output wire [0 : 0] gtwiz_userclk_rx_usrclk2_out
            .gtwiz_userclk_rx_active_out(gtwiz_userclk_rx_active_out[2]),                 // output wire [0 : 0] gtwiz_userclk_rx_active_out
            .gtwiz_reset_clk_freerun_in(gtwiz_reset_clk_freerun_in),                  // input wire [0 : 0] gtwiz_reset_clk_freerun_in
            .gtwiz_reset_all_in(sys_rst_all),                                  // input wire [0 : 0] gtwiz_reset_all_in
            .gtwiz_reset_tx_pll_and_datapath_in(gtwiz_reset_tx_pll_and_datapath_in[2]),//(1'b0-1019),  // input wire [0 : 0] gtwiz_reset_tx_pll_and_datapath_in
            .gtwiz_reset_tx_datapath_in(gtwiz_reset_tx_datapath_in[2]),//(1'b0-1019),                  // input wire [0 : 0] gtwiz_reset_tx_datapath_in
            .gtwiz_reset_rx_pll_and_datapath_in(gtwiz_reset_rx_pll_and_datapath_in[2]),//(1'b0-1019),  // input wire [0 : 0] gtwiz_reset_rx_pll_and_datapath_in
            .gtwiz_reset_rx_datapath_in(gtwiz_reset_rx_datapath_in[2]),//(1'b0-1019), 
            .gtwiz_reset_qpll0lock_in(qpll0lock_out),                      // input wire [0 : 0] gtwiz_reset_qpll0lock_in
            .gtwiz_reset_rx_cdr_stable_out(gtwiz_reset_rx_cdr_stable_out[2]),            // output wire [0 : 0] gtwiz_reset_rx_cdr_stable_out
            .gtwiz_reset_tx_done_out(gtwiz_reset_tx_done_out[2]),                        // output wire [0 : 0] gtwiz_reset_tx_done_out
            .gtwiz_reset_rx_done_out(gtwiz_reset_rx_done_out[2]),                         // output wire [0 : 0] gtwiz_reset_rx_done_out
            .gtwiz_reset_qpll0reset_out(gtwiz_reset_qpll0reset_out[2]),                  // output wire [0 : 0] gtwiz_reset_qpll0reset_out
            .gtwiz_userdata_tx_in(gtwiz_userdata_tx_in[2]),                              // input wire [63 : 0] gtwiz_userdata_tx_in
            .gtwiz_userdata_rx_out(gtwiz_userdata_rx_out[2]),                            // output wire [63 : 0] gtwiz_userdata_rx_out
            .gtyrxn_in(gtyrxn_in[2]),                                                    // input wire [0 : 0] gtyrxn_in
            .gtyrxp_in(gtyrxp_in[2]),                                                    // input wire [0 : 0] gtyrxp_in
            .qpll0clk_in(qpll0outclk_out[0]),                                                // input wire [0 : 0] qpll0clk_in
            .qpll0refclk_in(qpll0outrefclk_out[0]),                                          // input wire [0 : 0] qpll0refclk_in 
            .gtpowergood_out(gtpowergood_out[2]),                                        // output wire [0 : 0] gtpowergood_out
            .gtytxn_out(gtytxn_out[2]),                                                  // output wire [0 : 0] gtytxn_out
            .gtytxp_out(gtytxp_out[2]),                                                  // output wire [0 : 0] gtytxp_out
            .rxpmaresetdone_out(rxpmaresetdone_out[2]),                                  // output wire [0 : 0] rxpmaresetdone_out
            .txpmaresetdone_out(txpmaresetdone_out[2])
          );                    
      end if ( PORT_NUM == 4 ) begin: GT_4
         gtwizard_ultrascale_1 GT_Port4_inst (
            .gtwiz_userclk_tx_reset_in(gtwiz_userclk_tx_reset_in[3]),//(~txpmaresetdone_out[3]),//(sys_rst_all-1019),    // input wire [0 : 0] gtwiz_userclk_tx_reset_in
            .gtwiz_userclk_tx_srcclk_out(gtwiz_userclk_tx_srcclk_out[3]),                // output wire [0 : 0] gtwiz_userclk_tx_srcclk_out
            .gtwiz_userclk_tx_usrclk_out(gtwiz_userclk_tx_usrclk_out[3]),                // output wire [0 : 0] gtwiz_userclk_tx_usrclk_out
            .gtwiz_userclk_tx_usrclk2_out(gtwiz_userclk_tx_usrclk2_out[3]),              // output wire [0 : 0] gtwiz_userclk_tx_usrclk2_out
            .gtwiz_userclk_tx_active_out(gtwiz_userclk_tx_active_out[3]),                // output wire [0 : 0] gtwiz_userclk_tx_active_out
            .gtwiz_userclk_rx_reset_in(gtwiz_userclk_rx_reset_in[3]),//(~rxpmaresetdone_out[3]),//(sys_rst_all-1019),                    // input wire [0 : 0] gtwiz_userclk_rx_reset_in
            .gtwiz_userclk_rx_srcclk_out(gtwiz_userclk_rx_srcclk_out[3]),                // output wire [0 : 0] gtwiz_userclk_rx_srcclk_out
            .gtwiz_userclk_rx_usrclk_out(gtwiz_userclk_rx_usrclk_out[3]),                // output wire [0 : 0] gtwiz_userclk_rx_usrclk_out
            .gtwiz_userclk_rx_usrclk2_out(gtwiz_userclk_rx_usrclk2_out[3]),              // output wire [0 : 0] gtwiz_userclk_rx_usrclk2_out
            .gtwiz_userclk_rx_active_out(gtwiz_userclk_rx_active_out[3]),                 // output wire [0 : 0] gtwiz_userclk_rx_active_out
            .gtwiz_reset_clk_freerun_in(gtwiz_reset_clk_freerun_in),                  // input wire [0 : 0] gtwiz_reset_clk_freerun_in
            .gtwiz_reset_all_in(sys_rst_all),                                  // input wire [0 : 0] gtwiz_reset_all_in
            .gtwiz_reset_tx_pll_and_datapath_in(gtwiz_reset_tx_pll_and_datapath_in[3]),//(1'b0-1019),  // input wire [0 : 0] gtwiz_reset_tx_pll_and_datapath_in
            .gtwiz_reset_tx_datapath_in(gtwiz_reset_tx_datapath_in[3]),//(1'b0-1019),                  // input wire [0 : 0] gtwiz_reset_tx_datapath_in
            .gtwiz_reset_rx_pll_and_datapath_in(gtwiz_reset_rx_pll_and_datapath_in[3]),//(1'b0-1019),  // input wire [0 : 0] gtwiz_reset_rx_pll_and_datapath_in
            .gtwiz_reset_rx_datapath_in(gtwiz_reset_rx_datapath_in[3]),//(1'b0-1019), 
            .gtwiz_reset_qpll0lock_in(qpll0lock_out),                      // input wire [0 : 0] gtwiz_reset_qpll0lock_in
            .gtwiz_reset_rx_cdr_stable_out(gtwiz_reset_rx_cdr_stable_out[3]),            // output wire [0 : 0] gtwiz_reset_rx_cdr_stable_out
            .gtwiz_reset_tx_done_out(gtwiz_reset_tx_done_out[3]),                        // output wire [0 : 0] gtwiz_reset_tx_done_out
            .gtwiz_reset_rx_done_out(gtwiz_reset_rx_done_out[3]),                         // output wire [0 : 0] gtwiz_reset_rx_done_out
            .gtwiz_reset_qpll0reset_out(gtwiz_reset_qpll0reset_out[3]),                  // output wire [0 : 0] gtwiz_reset_qpll0reset_out
            .gtwiz_userdata_tx_in(gtwiz_userdata_tx_in[3]),                              // input wire [63 : 0] gtwiz_userdata_tx_in
            .gtwiz_userdata_rx_out(gtwiz_userdata_rx_out[3]),                            // output wire [63 : 0] gtwiz_userdata_rx_out
            .gtyrxn_in(gtyrxn_in[3]),                                                    // input wire [0 : 0] gtyrxn_in
            .gtyrxp_in(gtyrxp_in[3]),                                                    // input wire [0 : 0] gtyrxp_in
            .qpll0clk_in(qpll0outclk_out[0]),                                                // input wire [0 : 0] qpll0clk_in
            .qpll0refclk_in(qpll0outrefclk_out[0]),                                          // input wire [0 : 0] qpll0refclk_in 
            .gtpowergood_out(gtpowergood_out[3]),                                        // output wire [0 : 0] gtpowergood_out
            .gtytxn_out(gtytxn_out[3]),                                                  // output wire [0 : 0] gtytxn_out
            .gtytxp_out(gtytxp_out[3]),                                                  // output wire [0 : 0] gtytxp_out
            .rxpmaresetdone_out(rxpmaresetdone_out[3]),                                  // output wire [0 : 0] rxpmaresetdone_out
            .txpmaresetdone_out(txpmaresetdone_out[3])
          );            
      end
   endgenerate
 
endmodule
