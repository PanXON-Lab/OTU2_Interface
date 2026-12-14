`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: BUPT
// Engineer: BitaoPan
// 
// Create Date: 2026/09/26 14:55:41
// Design Name: 
// Module Name: OTU2_ports
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: Top Module of OTU2 Interface
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module OTU2_ports # ( 
  parameter PORT_NUM_OTU = 2,
  parameter PORT_NUM_ETH = 2
)(  
    input  wire REFCLK_GT_P_OTU,
    input  wire REFCLK_GT_N_OTU,    
    input  wire sys_rst,
    input  wire sys_clk_100,
    input  wire sys_clk_p,
    input  wire sys_clk_n,
    output reg  sys_clk_led, 
    output reg  pll_clk_led,
    output wire [1:0]                   SFP_RS_1, 
    output wire [1:0]                   SFP_RS_2,
    output wire [3:0]                   SFP_TX_disable, 
    output  wire                        QSFP_ResetL,
    output  wire                        QSFP_LPMode,   
    input wire  [PORT_NUM_OTU - 1 : 0]      gtyrxn_in_otu,
    input wire  [PORT_NUM_OTU - 1 : 0]      gtyrxp_in_otu, 
    output wire [PORT_NUM_OTU - 1 : 0]      gtytxn_out_otu,
    output wire [PORT_NUM_OTU - 1 : 0]      gtytxp_out_otu 

); 

assign SFP_RS_1 = 2'b11; assign SFP_RS_2 = 2'b11; assign   SFP_TX_disable = 4'b0000; assign QSFP_ResetL = 1'b1; assign QSFP_LPMode = 1'b0;

wire gtwiz_reset_clk_freerun_in_1; wire  gtwiz_reset_clk_freerun_in; wire  gtrefclk00_in; wire  sys_rst_all; reg [31:0] cnt; reg [31:0] cnt1;
 

  IBUFDS_GTE4 IBUFDS_GTE4_MGTREFCLK1_X0Y2_INST (
    .I     (REFCLK_GT_P_OTU),
    .IB    (REFCLK_GT_N_OTU),
    .CEB   (1'b0),
    .O     (gtrefclk00_in),
    .ODIV2 ()
  );
  
 button_reset_debouncer # ( .DEBOUNCE_COUNT(1000) )
 button_debouncer(
			.CLK(syspll_clk250),
			.RST_IN_N(syspll_locked),
			.BUTTON_IN(sys_rst),
			.RST_OUT(sys_rst_all) ); //1019
  
wire syspll_clk250; wire ETH_clk; wire syspll_locked; wire clk_opu; wire opu_clk_locked; wire sys_clk; wire sys_clk_G; 

clk_wiz_0 inst_clk(
	.clk_in1_p(sys_clk_p),
	.clk_in1_n(sys_clk_n),
	//.clk_in1(sys_clk_G),
	.clk_250 (syspll_clk250),
	.clk_out2(ETH_clk),
	.clk_156m25(clk_opu),
	.reset(1'b0),//(sys_rst_all -1019),
	.locked (syspll_locked)
);

always@(posedge clk_opu)begin
    if(sys_rst_all) cnt <= 0;
    else if(cnt <= 31'd50000000) cnt <= cnt +1;
         else cnt <= 1'b0; 
    if(cnt >= 31'd25000000) sys_clk_led <= 1'b0;
    else sys_clk_led <= 1'b1;
end

always@(posedge ETH_clk)begin
    if(sys_rst_all) cnt1 <= 0;
    else if(cnt1 <= 31'd50000000) cnt1 <= cnt1 +1;
         else cnt1 <= 1'b0; 
    if(cnt1 >= 31'd25000000) pll_clk_led <= 1'b0;
    else pll_clk_led <= 1'b1;
end
///////////////////////////////////////////LOOP/////////////////////////////////////////////
wire loopOSU; wire loop257b;  wire loop_ETH; wire loop66b; wire loop64b; 
wire loop_OPU; wire loop_ODU; wire LOOP_GT_OTU;

vio_ctrl_2 vio_ctrl_mod (
  .clk(syspll_clk250),                // input wire clk
  .probe_out0(loop_ETH),  // output wire [0 : 0] probe_out0
  .probe_out1(loop64b),
  .probe_out2(loop66b),  // output wire [0 : 0] probe_out1
  .probe_out3(loop257b),  // output wire [0 : 0] probe_out2
  .probe_out4(loopOSU),
  .probe_out5(loop_OPU),
  .probe_out6(loop_ODU),
  .probe_out7(LOOP_GT_OTU),
  .probe_out8(Cross_Configure)  
);

///////////////////////////////////////////OTU-ODU PORTS//////////////////////////////////// 
wire  [PORT_NUM_OTU * 64 -1 : 0]  odu_in_data; wire  [PORT_NUM_OTU - 1 : 0]      odu_in_sop;  
wire  [PORT_NUM_OTU - 1 : 0]      odu_in_eop;  wire  [PORT_NUM_OTU - 1 : 0]      odu_in_vld;
wire [63:0] odu_data_in [PORT_NUM_OTU - 1 : 0];  ///////////////////////// 

wire [PORT_NUM_OTU * 64 -1 : 0]  odu_out_data; wire [PORT_NUM_OTU - 1 : 0]      odu_out_sop; 
wire [PORT_NUM_OTU - 1 : 0]      odu_out_eop;  wire [PORT_NUM_OTU - 1 : 0]      odu_out_vld;
wire [63:0] odu_data_out [PORT_NUM_OTU - 1 : 0];  ////////////////////////

wire [PORT_NUM_OTU - 1 : 0]      GT_reset_tx_done;     wire [PORT_NUM_OTU - 1 : 0]      GT_reset_rx_done; 
wire [PORT_NUM_OTU - 1 : 0]      GT_reset_tx_usrclk2;  wire [PORT_NUM_OTU - 1 : 0]      GT_reset_rx_usrclk2;  

wire [PORT_NUM_OTU - 1 : 0]      reset_rx_done_out;     wire [PORT_NUM_OTU - 1 : 0]      reset_tx_done_out;  

// ODU_Row_data_out interface is input of the OTU framer
wire [3:0] ODU_Row_num_out [PORT_NUM_OTU - 1 : 0]; wire [11:0] ODU_Column_num_out [PORT_NUM_OTU - 1 : 0]; 
wire [63:0] ODU_Row_data_out [PORT_NUM_OTU - 1 : 0]; wire [PORT_NUM_OTU - 1 : 0] ODU_Row_start_out; 
wire [PORT_NUM_OTU - 1 : 0] ODU_Row_valid_out; wire [PORT_NUM_OTU - 1 : 0]ODU_Row_end_out; 
// ODU_Row_data_in interface is out of the OTU framer    
wire [63:0] ODU_Row_data_in [PORT_NUM_OTU - 1 : 0]; wire [PORT_NUM_OTU - 1 : 0] ODU_Row_start_in; 
wire [PORT_NUM_OTU - 1 : 0] ODU_Row_valid_in; wire [PORT_NUM_OTU - 1 : 0] ODU_Row_end_in; 

assign ODU_Row_start_in = odu_out_sop; 
assign ODU_Row_valid_in = odu_out_vld;
assign ODU_Row_end_in = odu_out_eop;
 
genvar J;
generate
   for (J = 0; J <= PORT_NUM_OTU-1; J = J + 1)
      begin: assign_odu_data
          assign odu_data_out[J] = odu_out_data[ (J+1)*64 -1:J * 64 ] ;
          assign ODU_Row_data_in[J] = odu_out_data[ (J+1)*64 -1:J * 64 ] ;
          assign odu_in_data[ (J+1)*64 -1:J * 64 ]  = (LOOP_GT_OTU)? odu_data_in[J]:ODU_Row_data_out[J];          
   end
endgenerate
wire FREE_CLK_OTU; assign FREE_CLK_OTU = ETH_clk;
OTU2_Ports # ( 
  .PORT_NUM (PORT_NUM_OTU)
) OTU2_Ports_inst (  
    .gtwiz_reset_clk_freerun_in(FREE_CLK_OTU),
    .gtrefclk00_in(gtrefclk00_in),   
    .sys_rst_all(sys_rst_all),  
   
    .gtyrxn_in(gtyrxn_in_otu),
    .gtyrxp_in(gtyrxp_in_otu), 
    .gtytxn_out(gtytxn_out_otu),
    .gtytxp_out(gtytxp_out_otu),
    
    .GT_reset_tx_done(GT_reset_tx_done),
    .GT_reset_rx_done(GT_reset_rx_done),
    
    .reset_rx_done_out(reset_rx_done_out),
    .reset_tx_done_out(reset_tx_done_out),
    
    .GT_reset_tx_usrclk2(GT_reset_tx_usrclk2),
    .GT_reset_rx_usrclk2(GT_reset_rx_usrclk2),  
      
    .odu_in_data(odu_in_data),
    .odu_in_sop((LOOP_GT_OTU)? odu_in_sop:ODU_Row_start_out),  //LOOP_GT_OTU = 1 loops back the OTU framer interface for a loopback test
    .odu_in_eop((LOOP_GT_OTU)? odu_in_eop:ODU_Row_end_out),
    .odu_in_vld((LOOP_GT_OTU)? odu_in_vld:ODU_Row_valid_out),
    
    .odu_out_data(odu_out_data),
    .odu_out_sop(odu_out_sop), 
    .odu_out_eop(odu_out_eop),
    .odu_out_vld(odu_out_vld)
);
///////////////////////////////////////////ODU-loop////////////////////////////////////

wire [66:0] dout_1 [PORT_NUM_OTU - 1 : 0];
reg  [PORT_NUM_OTU - 1 : 0] wr_en_1;
reg  [PORT_NUM_OTU - 1 : 0] rd_en_1; 
wire [PORT_NUM_OTU - 1 : 0] full_1;
wire [PORT_NUM_OTU - 1 : 0] empty_1; 
genvar K;
generate
   for (K = 0; K <= PORT_NUM_OTU-1; K = K + 1)
      begin: LOOP
        assign odu_data_in[K] = dout_1[K][66:3]; 
        assign odu_in_sop[K] = dout_1[K][2];  
        assign odu_in_eop[K] = dout_1[K][1]; 
        assign odu_in_vld[K] = dout_1[K][0]; 
        always@(posedge GT_reset_rx_usrclk2[K]) begin
            if(sys_rst_all || GT_reset_rx_done[K]) wr_en_1[K] <= 1'b0;
            else  if(full_1[K]) wr_en_1[K] <= 1'b0; else  wr_en_1[K] <= 1'b1;  
        end
        always@(posedge GT_reset_tx_usrclk2[K]) begin
            if(sys_rst_all || GT_reset_tx_done[K]) rd_en_1[K] <= 1'b0;
            else  if(empty_1[K]) rd_en_1[K] <= 1'b0; else  rd_en_1[K] <= 1'b1; 
        end
        fifo_generator_11 fifo_odu (
            .rst(GT_reset_tx_done[K] || sys_rst_all || GT_reset_rx_done[K]),  
            .wr_clk(GT_reset_rx_usrclk2[K]),            
            .rd_clk(GT_reset_tx_usrclk2[K]),         
            .din({odu_data_out[K],odu_out_sop[K],odu_out_eop[K],odu_out_vld[K]}),                
            .wr_en(wr_en_1[K]),           
            .rd_en(rd_en_1[K]),            
            .dout(dout_1[K]),                
            .full(full_1[K]),                
            .empty(empty_1[K]),              
            .wr_rst_busy( ),  
            .rd_rst_busy( )  
        );
   end
endgenerate

///////////////////////////////////////////////////////////////////////////////////
endmodule

