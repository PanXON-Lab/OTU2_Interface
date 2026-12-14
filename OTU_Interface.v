 module OTU_Interface(  
    input  wire sys_rst_all,  
    input  wire Rx_usrclk2,
    input  wire Tx_usrclk2,
    
    input GT_reset_tx_done_out,
    input GT_reset_rx_done_out,
    input gtwiz_reset_rx_done_out,
    
    input wire [63 : 0] GT_RX_Data,
    output wire [63 : 0] GT_TX_Data,
    input wire enable_scrambling, 
    input wire enable_Descrambling,
    input wire bypass_FEC,
    
    input wire [63:0] odu_data_in, ///////////////////////input ODU interface///////////////////////
    input wire odu_data_in_sop,    ///////////////////////input ODU interface///////////////////////
    input wire odu_data_in_eop,    ///////////////////////input ODU interface///////////////////////
    input wire odu_data_in_valid,  ///////////////////////input ODU interface///////////////////////
 
    output reg [63:0] odu_data_out,   ///////////////////////output ODU interface///////////////////////
    output reg odu_data_out_valid,   ///////////////////////output ODU interface/////////////////////// 
    output reg odu_data_out_sop,    ///////////////////////output ODU interface///////////////////////
    output reg odu_data_out_eop    ///////////////////////output ODU interface/////////////////////// 
    
    );
 function[63:0] data_inverse_64 ;
      input [63:0] data_in;
      integer n; 
      begin
           for(n = 0; n < 64; n=n+1 ) begin 
                data_inverse_64[n] = data_in[63-n];
           end
      end
endfunction
// wire [63:0] odu_data_in; ///////////////////////input ODU interface///////////////////////
// wire odu_data_in_sop;    ///////////////////////input ODU interface///////////////////////
// wire odu_data_in_eop;    ///////////////////////input ODU interface///////////////////////
// wire odu_data_in_valid;  ///////////////////////input ODU interface///////////////////////
 
// reg [63:0] odu_data_out;   ///////////////////////output ODU interface///////////////////////
// reg odu_data_out_valid;   ///////////////////////output ODU interface/////////////////////// 
// reg odu_data_out_sop;    ///////////////////////output ODU interface///////////////////////
// reg odu_data_out_eop;   ///////////////////////output ODU interface///////////////////////

wire gtwiz_userclk_tx_usrclk2_out ; 
wire gtwiz_userclk_rx_usrclk2_out ; 

assign gtwiz_userclk_tx_usrclk2_out = Tx_usrclk2; 
assign gtwiz_userclk_rx_usrclk2_out = Rx_usrclk2; 

reg [63:0] OTU_Data; wire [63:0] OTU_Data_descrambled;
reg OTU_Aligned_per_frame; 
reg OTU_Aligned; 


//ila_0 ila (
//	.clk(gtwiz_userclk_rx_usrclk2_out), // input wire clk 
//	.probe0(OTU_Data), // input wire [63:0]  probe0  
//	.probe1(OTU_Aligned_per_frame) // input wire [0:0]  probe1
//);
 
////////////////////////////////////////////////////////////////GT RX ALIGN/////////////////////////////////////////////////////////////////////
 
always@(posedge gtwiz_userclk_rx_usrclk2_out) begin
//    if(sys_rst_all) wr_en <= 1'b0;
//    else  if(full) wr_en <= 1'b0; else  wr_en <= 1'b1; 
    OTU_Data <= data_inverse_64(OTU_GT_RX); 
    OTU_Aligned_per_frame <= Rx_Aligned_per_frame; 
    OTU_Aligned <= Rx_Aligned; 
end
//always@(posedge gtwiz_userclk_tx_usrclk2_out) begin
//    if(sys_rst_all) rd_en <= 1'b0;
//    else  if(empty) rd_en <= 1'b0; else  rd_en <= 1'b1; 
//end
reg [63:0] RX_Data_inverse;
wire Rx_Aligned;
wire Rx_Aligned_per_frame;
wire [63:0] OTU_GT_RX;
reg [63:0] RX_Aligned_Data_inverse;

(* dont_touch="true" *) 
RX_Word_Aligner# (
  .D_WIDTH(64),
  .MATCH_WORDS(48'h1414146f6f6f) //f6f6f6282828
)rx_aligner( 
  .sys_reset_all_in(GT_reset_rx_done_out),//(sys_rst_all-1019),
  .gt_rx_usrclk2(gtwiz_userclk_rx_usrclk2_out),
  .gt_rx_active(gtwiz_reset_rx_done_out),//(gtwiz_userclk_rx_active_out && gtwiz_reset_rx_done_out && rxpmaresetdone_out && gtwiz_reset_rx_cdr_stable_out),
  .SOF(1'b0), ///////////////////////////
  .Rx_Aligned(Rx_Aligned),
  .Rx_Align_per_frame(Rx_Aligned_per_frame),
  .gt_rxdata_in(GT_RX_Data),//(RX_Data_inverse),
  .gt_rxdata_slip_out(OTU_GT_RX) 
); 

////////////////////////////////////////////////////////////////De-Scrambling /////////////////////////////////////////////////////////////////////
wire GT_RX_Aligned_per_frame; 
wire GT_RX_Aligned;  

DeScrambler_new descrambler_inst(
    .i_descr_en(enable_Descrambling), 
    .i_clk(gtwiz_userclk_rx_usrclk2_out),  
    .i_rst( GT_reset_rx_done_out || sys_rst_all ),
    .aligned(OTU_Aligned),
    .aligned_per_frame(OTU_Aligned_per_frame), 
    .i_descr_data(OTU_Data),  
    .o_descr_data(OTU_Data_descrambled),
    .aligned_DS(GT_RX_Aligned),
    .aligned_per_frame_DS(GT_RX_Aligned_per_frame)  
);

////////////////////////////////////////////////////////////////De-FEC /////////////////////////////////////////////////////////////////////

wire[63:0]	     de_fec_data [1:0];
wire[1:0]		 de_fec_data_sop;
wire[1:0]		 de_fec_data_eop;
wire[1:0]		 de_fec_data_valid; 

wire[63:0]	     de_fec_data_out [1:0];
wire[1:0]		 de_fec_data_out_sop;
wire[1:0]		 de_fec_data_out_eop;
wire[1:0]		 de_fec_data_out_valid;
 
//wire [63:0] GT_RX_Data;


//assign GT_RX_Data = OTU_Data;

//assign GT_RX_Aligned_per_frame = OTU_Aligned_per_frame;  
//assign GT_RX_Aligned = OTU_Aligned;   
wire clk_otu_rx_half; 

ODU_De_shaper GT_RX_Shaper(
        .clk_otu_rx(gtwiz_userclk_rx_usrclk2_out),  //   
        .rst( GT_reset_rx_done_out || sys_rst_all ),  //(GT_reset_rx_done_out),//
        .Rx_Aligned(GT_RX_Aligned),  
        .Rx_Align_per_frame(GT_RX_Aligned_per_frame), 
        .clk_otu_rx_half(clk_otu_rx_half),  //  
        .GT_aligned_in(OTU_Data_descrambled),//(OTU_Data-1022), 
        .de_fec_data_0(de_fec_data[0]),
        .de_fec_data_1(de_fec_data[1]),
        .de_fec_data_sop(de_fec_data_sop),
        .de_fec_data_eop(de_fec_data_eop),
        .de_fec_data_valid(de_fec_data_valid)
    );     
wire rst_DeFEC;   
//vio_0 vio_rst (
//  .clk(~clk_otu_rx_half),    // input wire [0 : 0] probe_in0
//  .probe_out0(rst_DeFEC)  // output wire [0 : 0] probe_out0
//);
assign rst_DeFEC = 1'b0;     
(* dont_touch="true" *) 
DeFEC_top DeFEC_top_inst
(
    .clk_otu(~clk_otu_rx_half),
    .rst_otu(GT_reset_rx_done_out || sys_rst_all || rst_DeFEC ),//(GT_reset_rx_done_out),//
    .RX_Aligned(GT_RX_Aligned),  
    .RX_Align_per_frame(GT_RX_Aligned_per_frame), 
    .bypass_FEC(bypass_FEC),
 
    .de_fec_data_in0(de_fec_data[0]),
    .de_fec_data_in_sop0(de_fec_data_sop[0]),
    .de_fec_data_in_eop0(de_fec_data_eop[0]),
    .de_fec_data_in_valid0(de_fec_data_valid[0]),
    .de_fec_data_in1(de_fec_data[1]),
    .de_fec_data_in_sop1(de_fec_data_sop[1]),
    .de_fec_data_in_eop1(de_fec_data_eop[1]),
    .de_fec_data_in_valid1(de_fec_data_valid[1]),
   
    .de_fec_data_out0(de_fec_data_out[0]),
    .de_fec_data_out_sop0(de_fec_data_out_sop[0]),
    .de_fec_data_out_eop0(de_fec_data_out_eop[0]),
    .de_fec_data_out_valid0(de_fec_data_out_valid[0]),
    .de_fec_data_out1(de_fec_data_out[1]),
    .de_fec_data_out_sop1(de_fec_data_out_sop[1]),
    .de_fec_data_out_eop1(de_fec_data_out_eop[1]),
    .de_fec_data_out_valid1(de_fec_data_out_valid[1])
);  

//ila_3 ila_defec (
//	.clk(~clk_otu_rx_half), // input wire clk 
//	.probe0(de_fec_data[0]), // input wire [63:0]  probe0  
//	.probe1(de_fec_data_sop[0]), // input wire [0:0]  probe1 
//	.probe2(de_fec_data_eop[0]), // input wire [0:0]  probe2 
//	.probe3(de_fec_data_valid[0]), // input wire [0:0]  probe3 
//	.probe4(de_fec_data[1]), // input wire [63:0]  probe4 
//	.probe5(de_fec_data_sop[1]), // input wire [0:0]  probe5 
//	.probe6(de_fec_data_eop[1]), // input wire [0:0]  probe6 
//	.probe7(de_fec_data_valid[1]), // input wire [0:0]  probe7 
//	.probe8(de_fec_data_out[0]), // input wire [63:0]  probe8 
//	.probe9(de_fec_data_out_sop[0]), // input wire [0:0]  probe9 
//	.probe10(de_fec_data_out_eop[0]), // input wire [0:0]  probe10 
//	.probe11(de_fec_data_out_valid[0]), // input wire [0:0]  probe11 
//	.probe12(de_fec_data_out[1]), // input wire [63:0]  probe12 
//	.probe13(de_fec_data_out_sop[1]), // input wire [0:0]  probe13 
//	.probe14(de_fec_data_out_eop[1]), // input wire [0:0]  probe14 
//	.probe15(de_fec_data_out_valid[1]) // input wire [0:0]  probe15
//);

reg [1:0] odu_data_valid;
reg       odu_data_valid_t;
reg [1:0] odu_data_sop;
reg [1:0] odu_data_sop_1;
reg [1:0] odu_data_eop;
reg [1:0] odu_data_eop_1;
 
ila_1 ila111 (
	.clk(gtwiz_userclk_rx_usrclk2_out),  
	.probe0(odu_data_out), // input wire [63:0]  probe0  
	.probe1(odu_data_out_valid), // input wire [0:0]  probe1 
	.probe2(odu_data_out_sop), // input wire [0:0]  probe2 
	.probe3(odu_data_out_eop), // input wire [0:0]  probe3
	.probe4(OTU_Data),//(GT_RX_Data), // input wire [0:0]  probe2 
	.probe5(GT_RX_Aligned_per_frame) // input wire [0:0]  probe3
); 
//assign odu_data_out_valid = |de_fec_data_out_valid; //odu_data_valid_t; 
//assign odu_data_out_sop =  de_fec_data_out_sop[0]; //(& odu_data_sop) && odu_data_out_valid; 
//assign odu_data_out_eop =  de_fec_data_out_eop[1]; //(& odu_data_eop) && odu_data_out_valid; 

always@(posedge gtwiz_userclk_rx_usrclk2_out)begin 
    odu_data_valid_t <= (& de_fec_data_out_valid) || de_fec_data_out_valid[1];
    odu_data_valid <= de_fec_data_out_valid ;
    odu_data_sop <= de_fec_data_out_sop ;
    odu_data_eop_1 <= de_fec_data_out_eop ; 
    odu_data_eop <= odu_data_eop_1 ;
    
    odu_data_out_valid <= (de_fec_data_out_valid[0] && clk_otu_rx_half)||(de_fec_data_out_valid[1] && (~clk_otu_rx_half)); //odu_data_valid_t; 
    odu_data_out_sop <=  de_fec_data_out_sop[0] && clk_otu_rx_half; //(& odu_data_sop) && odu_data_out_valid; 
    odu_data_out_eop <=  de_fec_data_out_eop[1] && (~clk_otu_rx_half); //(& odu_data_eop) && odu_data_out_valid; 
    if(clk_otu_rx_half) begin
        if(de_fec_data_out_valid[0]) odu_data_out <= de_fec_data_out[0];   
        else odu_data_out <= 64'd0;            
    end
    else begin
        if(de_fec_data_out_valid[1]) odu_data_out <= de_fec_data_out[1];   
        else odu_data_out <= 64'd0;          
    end
end

////////////////////////////////////////////////////////////////FEC /////////////////////////////////////////////////////////////////////
 
wire clk_otu_tx_half;
wire  [63:0]  odu_data_shaper [1:0];
wire  [1:0]   odu_data_sop_shaper;
wire  [1:0]   odu_data_eop_shaper;
wire  [1:0]   odu_data_valid_shaper;

ODU2_Shaper in_shaper(
        .rst_sys (GT_reset_tx_done_out || sys_rst_all ),//(GT_reset_tx_done_out),//
        .clk_otu_tx(gtwiz_userclk_tx_usrclk2_out),  //  
        .clk_otu_tx_half(clk_otu_tx_half),  // 
        .odu_data_in(odu_data_in),
        .odu_data_in_sop(odu_data_in_sop),
        .odu_data_in_eop(odu_data_in_eop),
        .odu_data_in_valid(odu_data_in_valid),
        
        .odu_data_shaper_0(odu_data_shaper[0]),
        .odu_data_shaper_1(odu_data_shaper[1]),
        .odu_data_sop_shaper(odu_data_sop_shaper),
        .odu_data_eop_shaper(odu_data_eop_shaper),
        .odu_data_valid_shaper(odu_data_valid_shaper)
    );
 
wire [63:0]	     fec_data_out [1:0];
wire [1:0]		 fec_data_out_sop;
wire [1:0]		 fec_data_out_eop;
wire [1:0]		 fec_data_out_valid;
reg  [63:0]       fec_data_out_shaper; 
wire [63:0]       fec_data_out_shaper_scrambled; 
assign GT_TX_Data = data_inverse_64(fec_data_out_shaper_scrambled);//(fec_data_out_shaper-1022);

////////////////////////////////////////////////////////////////Scrambling /////////////////////////////////////////////////////////////////////

Scrambler_new scrambler_mod(
    .i_scr_en(enable_scrambling),  
    .i_clk(gtwiz_userclk_tx_usrclk2_out),  
    .i_rst(GT_reset_tx_done_out || sys_rst_all), 
    .i_data_in(fec_data_out_shaper), 
    .o_scr_data(fec_data_out_shaper_scrambled) 
);

//ila_2 ilaaa (
//	.clk(gtwiz_userclk_tx_usrclk2_out), // input wire clk .probe0(probe0), // input wire [63:0]  probe0  
//	.probe0(fec_data_out[1]), // input wire [63:0]  probe1 
//	.probe1(fec_data_out[0]), // input wire [63:0]  probe2 
//	.probe2(odu_data_shaper[1]), // input wire [0:0]  probe3 
//	.probe3(odu_data_shaper[0]), // input wire [0:0]  probe4 
//	.probe4(fec_data_out_sop), // input wire [0:0]  probe5 
//	.probe5(fec_data_out_eop), // input wire [0:0]  probe6 
//	.probe6(fec_data_out_valid), // input wire [0:0]  probe7 
//	.probe7(odu_data_sop_shaper), // input wire [0:0]  probe8
//	.probe8(odu_data_eop_shaper), // input wire [0:0]  probe7 
//	.probe9(odu_data_valid_shaper), // input wire [0:0]  probe8
//	.probe10(fec_data_out_shaper) // input wire [0:0]  probe8
//); 
ila_1 ila222 (
	.clk(gtwiz_userclk_tx_usrclk2_out),  
	.probe0(odu_data_in), // input wire [63:0]  probe0  
	.probe1(odu_data_in_sop), // input wire [0:0]  probe1 
	.probe2(odu_data_in_eop), // input wire [0:0]  probe2 
	.probe3(odu_data_in_valid), // input wire [0:0]  probe3
	.probe4(fec_data_out_shaper),//(GT_RX_Data), // input wire [0:0]  probe2 
	.probe5( ) // input wire [0:0]  probe3
);  

always@(posedge gtwiz_userclk_tx_usrclk2_out)begin 
    if(clk_otu_tx_half) begin
        if(fec_data_out_valid[0]) fec_data_out_shaper <= fec_data_out[0];   
        else fec_data_out_shaper <= 64'd0;            
    end
    else begin
        if(fec_data_out_valid[1]) fec_data_out_shaper <= fec_data_out[1];   
        else fec_data_out_shaper <= 64'd0;   
    end
end
  
FEC_top FEC_inst 
(
    .clk_otu(clk_otu_tx_half),
    .rst_otu(GT_reset_tx_done_out || sys_rst_all),//(GT_reset_tx_done_out),//
    
    .fec_data_in(odu_data_shaper[0]),
    .fec_data_in_sop(odu_data_sop_shaper[0]),
    .fec_data_in_eop(odu_data_eop_shaper[0]),
    .fec_data_in_valid(odu_data_valid_shaper[0]),
    .bypass_FEC(bypass_FEC),
    .fec_data_out(fec_data_out[0]),
    .fec_data_out_sop(fec_data_out_sop[0]),
    .fec_data_out_eop(fec_data_out_eop[0]),
    .fec_data_out_valid(fec_data_out_valid[0])
);

FEC_top FEC_inst_1 
( 
    .clk_otu(~clk_otu_tx_half),
    .rst_otu(GT_reset_tx_done_out || sys_rst_all),//(GT_reset_tx_done_out),//
    
    .fec_data_in(odu_data_shaper[1]),
    .fec_data_in_sop(odu_data_sop_shaper[1]),
    .fec_data_in_eop(odu_data_eop_shaper[1]),
    .fec_data_in_valid(odu_data_valid_shaper[1]),
    .bypass_FEC(bypass_FEC),
    .fec_data_out(fec_data_out[1]),
    .fec_data_out_sop(fec_data_out_sop[1]),
    .fec_data_out_eop(fec_data_out_eop[1]),
    .fec_data_out_valid(fec_data_out_valid[1])
);

endmodule
