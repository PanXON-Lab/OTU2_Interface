`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: BUPT
// Engineer: Bitao Pan 
// 
// Create Date: 2024/02/23 17:43:26
// Design Name: 
// Module Name: DeFEC_top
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
module DeFEC_top ( 
    input clk_otu, 
    input rst_otu,
    input RX_Aligned,
    input RX_Align_per_frame,

    input [63:0] de_fec_data_in1,
    input de_fec_data_in_sop1,
    input de_fec_data_in_eop1,
    input de_fec_data_in_valid1,
    input bypass_FEC, 
    
    input [63:0] de_fec_data_in0,
    input de_fec_data_in_sop0,
    input de_fec_data_in_eop0,
    input de_fec_data_in_valid0,

    output [63:0] de_fec_data_out1,
    output de_fec_data_out_sop1,
    output de_fec_data_out_eop1,
    output de_fec_data_out_valid1,
    
    output [63:0] de_fec_data_out0,
    output de_fec_data_out_sop0,
    output de_fec_data_out_eop0,
    output de_fec_data_out_valid0
);
 
  wire [15 : 0] event_s_input_tlast_missing;
  wire [15 : 0] event_s_input_tlast_unexpected;
  reg [7 : 0] s_axis_input_tdata[15:0];
  reg [15 : 0] s_axis_input_tvalid;
  wire [15 : 0] s_axis_input_tready;
  reg [15 : 0] s_axis_input_tlast;
  wire [7 : 0] m_axis_output_tdata[15 : 0];
  wire [15 : 0] m_axis_output_tvalid;
  wire [15 : 0] m_axis_output_tlast;
  reg [15 : 0] m_axis_output_tready;
  wire [7 : 0] m_axis_stat_tdata[15 : 0];
  wire [15 : 0] m_axis_stat_tvalid;
  reg [15 : 0] m_axis_stat_tready;
  wire [15 : 0] event_s_ctrl_tdata_invalid;
  
  reg valid_tmp_1; 
  reg valid_tmp_0; 
  
//  assign s_axis_input_tdata[7] = de_fec_data_in1[7 : 0];
//  assign s_axis_input_tdata[6] = de_fec_data_in1[15 : 8];
//  assign s_axis_input_tdata[5] = de_fec_data_in1[23 : 16];
//  assign s_axis_input_tdata[4] = de_fec_data_in1[31 : 24];
//  assign s_axis_input_tdata[3] = de_fec_data_in1[39 : 32];
//  assign s_axis_input_tdata[2] = de_fec_data_in1[47 : 40];
//  assign s_axis_input_tdata[1] = de_fec_data_in1[55 : 48];
//  assign s_axis_input_tdata[0] = de_fec_data_in1[63 : 56];
  
//  assign s_axis_input_tdata[15] =  de_fec_data_in0[7 : 0];
//  assign s_axis_input_tdata[14] =  de_fec_data_in0[15 : 8];
//  assign s_axis_input_tdata[13] = de_fec_data_in0[23 : 16];
//  assign s_axis_input_tdata[12] = de_fec_data_in0[31 : 24];
//  assign s_axis_input_tdata[11] = de_fec_data_in0[39 : 32];
//  assign s_axis_input_tdata[10] = de_fec_data_in0[47 : 40];
//  assign s_axis_input_tdata[9] = de_fec_data_in0[55 : 48];
//  assign s_axis_input_tdata[8] = de_fec_data_in0[63 : 56];
  
//  assign s_axis_input_tvalid = { {8{de_fec_data_in_valid0}},{8{de_fec_data_in_valid1}} };
//  assign s_axis_input_tlast =  { {8{de_fec_data_in_eop0}},  {8{de_fec_data_in_eop1}} };
 
  reg  [1:0]de_fec_data_out_sop_reg;
  reg  [63:0] de_fec_data_out_reg [1:0];
  reg  [1:0]de_fec_data_out_eop_reg;
  reg  [1:0]de_fec_data_out_valid_reg; 
  
  assign de_fec_data_out_sop0 = (bypass_FEC)? de_fec_data_in_sop0 : de_fec_data_out_sop_reg[0];
  assign de_fec_data_out0 = (bypass_FEC)? de_fec_data_in0 : de_fec_data_out_reg[0];
  assign de_fec_data_out_eop0 = (bypass_FEC)? de_fec_data_in_eop0 : de_fec_data_out_eop_reg[0];
  assign de_fec_data_out_valid0 = (bypass_FEC)? de_fec_data_in_valid0 : de_fec_data_out_valid_reg[0];
  
  assign de_fec_data_out_sop1 = (bypass_FEC)? de_fec_data_in_sop1 : de_fec_data_out_sop_reg[1];
  assign de_fec_data_out1 = (bypass_FEC)? de_fec_data_in1 : de_fec_data_out_reg[1];
  assign de_fec_data_out_eop1 = (bypass_FEC)? de_fec_data_in_eop1 : de_fec_data_out_eop_reg[1];
  assign de_fec_data_out_valid1 = (bypass_FEC)? de_fec_data_in_valid1 : de_fec_data_out_valid_reg[1];
  
  reg [1:0] rst_ctrl;
  reg [1:0] rst_active; 
  reg RX_Align_per_frame_t;
  
  reg [63:0] de_fec_data_in1_t; 
  reg de_fec_data_in_eop1_t;
  reg de_fec_data_in_sop1_t;
  reg de_fec_data_in_valid1_t;
    
 reg [63:0] de_fec_data_in0_t; 
 reg de_fec_data_in_eop0_t;
 reg de_fec_data_in_sop0_t;
 reg de_fec_data_in_valid0_t;
 
  always @(posedge clk_otu) begin 
     de_fec_data_in_sop0_t <= de_fec_data_in_sop0;
     de_fec_data_in_sop1_t <= de_fec_data_in_sop1; 
     
     de_fec_data_in1_t <= de_fec_data_in1; 
     de_fec_data_in_eop1_t <= de_fec_data_in_eop1; 
     de_fec_data_in_valid1_t <= de_fec_data_in_valid1; 
    
     de_fec_data_in0_t <= de_fec_data_in0; 
     de_fec_data_in_eop0_t <= de_fec_data_in_eop0; 
     de_fec_data_in_valid0_t <= de_fec_data_in_valid0; 
  end  
 
 
 always @(posedge clk_otu) begin 
    if ( rst_otu || (|event_s_input_tlast_unexpected[7:0]) ) begin //|| (|event_s_input_tlast_missing[7:0]) || (|event_s_input_tlast_unexpected[7:0])
         rst_ctrl[1] <= 1'b1;
    end  
    else if( rst_active[1] ) rst_ctrl[1] <= 1'b0;
 end 
 always @(posedge clk_otu) begin 
    if ( rst_otu || (|event_s_input_tlast_unexpected[15:8]) ) begin //|| (|event_s_input_tlast_missing[15:8]) || (|event_s_input_tlast_unexpected[15:8]) 
         rst_ctrl[0] <= 1'b1;
    end  
    else if( rst_active[0] ) rst_ctrl[0] <= 1'b0;
 end  
 
  always @(posedge clk_otu) begin 
    if ( rst_ctrl[0] ) begin
        if( RX_Aligned && ( & s_axis_input_tready[15:8] ) ) begin
            if(~de_fec_data_in_sop0_t && de_fec_data_in_sop0)  rst_active[0] <= 1'b1; else rst_active[0] <= 1'b0;
        end
        else rst_active[0] <= 1'b0; 
    end  
    else rst_active[0] <= 1'b1; 
  end 
      
  always @(posedge clk_otu) begin 
    if ( rst_ctrl[1] ) begin
        if( RX_Aligned && ( & s_axis_input_tready[7:0] ) ) begin
            if(~de_fec_data_in_sop1_t && de_fec_data_in_sop1)  rst_active[1] <= 1'b1; else rst_active[1] <= 1'b0;
        end
        else rst_active[1] <= 1'b0; 
    end  
    else rst_active[1] <= 1'b1; 
  end   
    
    always @(posedge clk_otu) begin 
    if (rst_otu ) begin  
        s_axis_input_tvalid <= 16'h0000;
        s_axis_input_tlast <=  16'h0000;
    end 
    else  begin  
        s_axis_input_tdata[7] <= de_fec_data_in1_t[7 : 0];
        s_axis_input_tdata[6] <= de_fec_data_in1_t[15 : 8];
        s_axis_input_tdata[5] <= de_fec_data_in1_t[23 : 16];
        s_axis_input_tdata[4] <= de_fec_data_in1_t[31 : 24];
        s_axis_input_tdata[3] <= de_fec_data_in1_t[39 : 32];
        s_axis_input_tdata[2] <= de_fec_data_in1_t[47 : 40];
        s_axis_input_tdata[1] <= de_fec_data_in1_t[55 : 48];
        s_axis_input_tdata[0] <= de_fec_data_in1_t[63 : 56]; 
        s_axis_input_tdata[15] <=  de_fec_data_in0_t[7 : 0];
        s_axis_input_tdata[14] <=  de_fec_data_in0_t[15 : 8];
        s_axis_input_tdata[13] <= de_fec_data_in0_t[23 : 16];
        s_axis_input_tdata[12] <= de_fec_data_in0_t[31 : 24];
        s_axis_input_tdata[11] <= de_fec_data_in0_t[39 : 32];
        s_axis_input_tdata[10] <= de_fec_data_in0_t[47 : 40];
        s_axis_input_tdata[9] <= de_fec_data_in0_t[55 : 48];
        s_axis_input_tdata[8] <= de_fec_data_in0_t[63 : 56];
        case(rst_active) 
        2'b00: begin  s_axis_input_tvalid <= 16'h0000;
                      s_axis_input_tlast <= 16'h0000; end
        2'b01: begin  s_axis_input_tvalid[15:8] <= {8{de_fec_data_in_valid0_t}};
                      s_axis_input_tlast [15:8]  <= {8{de_fec_data_in_eop0_t}}; 
                      s_axis_input_tvalid[7:0] <= 8'h00;
                      s_axis_input_tlast [7:0] <= 8'h00; end 
        2'b10: begin  s_axis_input_tvalid[15:8] <= 8'h00;
                      s_axis_input_tlast [15:8] <= 8'h00; 
                      s_axis_input_tvalid[7:0] <= {8{de_fec_data_in_valid1_t}};
                      s_axis_input_tlast [7:0]  <= {8{de_fec_data_in_eop1_t}}; end  
        2'b11: begin  s_axis_input_tvalid <= { {8{de_fec_data_in_valid0_t}},{8{de_fec_data_in_valid1_t}} };
                      s_axis_input_tlast <=  { {8{de_fec_data_in_eop0_t}},  {8{de_fec_data_in_eop1_t}} };   end                                         
        endcase     
    end 
  end
 
  always @(posedge clk_otu) begin 
    if (rst_otu) begin 
      de_fec_data_out_sop_reg <= 2'b00;
      de_fec_data_out_reg[0] <= 64'h0;
      de_fec_data_out_reg[1] <= 64'h0;
      de_fec_data_out_eop_reg <= 2'b00;
      de_fec_data_out_valid_reg <= 2'b00;
      valid_tmp_0 <= 1'b0;
      valid_tmp_1 <= 1'b0;
    end 
    else begin  
        valid_tmp_1 <=  m_axis_output_tvalid[7] ;
        valid_tmp_0 <=  m_axis_output_tvalid[15] ;
        de_fec_data_out_reg[1] <= {
          m_axis_output_tdata[0],
          m_axis_output_tdata[1],
          m_axis_output_tdata[2],
          m_axis_output_tdata[3],
          m_axis_output_tdata[4],
          m_axis_output_tdata[5],
          m_axis_output_tdata[6],
          m_axis_output_tdata[7]
        };
        de_fec_data_out_reg[0] <= {
          m_axis_output_tdata[8],
          m_axis_output_tdata[9],
          m_axis_output_tdata[10],
          m_axis_output_tdata[11],
          m_axis_output_tdata[12],
          m_axis_output_tdata[13],
          m_axis_output_tdata[14],
          m_axis_output_tdata[15]
        };        
        de_fec_data_out_valid_reg <= {m_axis_output_tvalid[7],m_axis_output_tvalid[15]};
        de_fec_data_out_eop_reg <= {m_axis_output_tlast[7],m_axis_output_tlast[15]};
        de_fec_data_out_sop_reg[1] <= !valid_tmp_1 && m_axis_output_tvalid[7];
        de_fec_data_out_sop_reg[0] <= !valid_tmp_0 && m_axis_output_tvalid[15];
      end  
    end
 
 
  genvar I;
  generate
    for (I = 0; I < 16; I = I + 1) begin : rs_dec
      rs_decoder rs_dec (
          .aclk(clk_otu),  
          .aresetn(~rst_otu),  
          .s_axis_input_tdata(s_axis_input_tdata[I]),  // input wire [7 : 0] s_axis_input_tdata
          .s_axis_input_tvalid(s_axis_input_tvalid[I]),  // input wire s_axis_input_tvalid
          .s_axis_input_tready(s_axis_input_tready[I]),  // output wire s_axis_input_tready
          .s_axis_input_tlast(s_axis_input_tlast[I]),  // input wire s_axis_input_tlast
          .m_axis_output_tdata(m_axis_output_tdata[I]),  // output wire [7 : 0] m_axis_output_tdata
          .m_axis_output_tvalid(m_axis_output_tvalid[I]),  // output wire m_axis_output_tvalid
          .m_axis_output_tlast(m_axis_output_tlast[I]),  // output wire m_axis_output_tlast 
          .m_axis_output_tready(16'hFFFF),//(m_axis_output_tready[I]),                      // input wire m_axis_output_tready 
          .m_axis_stat_tdata(m_axis_stat_tdata[I]),  // output wire [7 : 0] m_axis_stat_tdata
          .m_axis_stat_tvalid(m_axis_stat_tvalid[I]),  // output wire m_axis_stat_tvalid
          .m_axis_stat_tready(16'hFFFF),//(m_axis_stat_tready[I]),                          // input wire m_axis_stat_tready 
          .event_s_input_tlast_missing(event_s_input_tlast_missing[I]),        // output wire event_s_input_tlast_missing
          .event_s_input_tlast_unexpected(event_s_input_tlast_unexpected[I]),  // output wire event_s_input_tlast_unexpected 
          .event_s_ctrl_tdata_invalid(event_s_ctrl_tdata_invalid[I])          // output wire event_s_ctrl_tdata_invalid
      );
    end
  endgenerate

endmodule
/* 
module DeFEC_top (
    //clk_odu,
    clk_otu,
    //rst_odu,
    rst_otu,

    de_fec_data_in,
    de_fec_data_in_sop,
    de_fec_data_in_eop,
    de_fec_data_in_valid,

    de_fec_data_out,
    de_fec_data_out_sop,
    de_fec_data_out_eop,
    de_fec_data_out_valid
);

  //parameter FEC_or_DeFEC;

  //input clk_odu;
  input clk_otu;
  //input rst_odu;
  input rst_otu;

  input [63:0] de_fec_data_in;
  input de_fec_data_in_sop;
  input de_fec_data_in_eop;
  input de_fec_data_in_valid;

  output [63:0] de_fec_data_out;
  output de_fec_data_out_sop;
  output de_fec_data_out_eop;
  output de_fec_data_out_valid;

  wire [7 : 0] event_s_input_tlast_missing;
  wire [7 : 0] event_s_input_tlast_unexpected;
  wire [7 : 0] s_axis_input_tdata[7:0];
  wire [7 : 0] s_axis_input_tvalid;
  wire [7 : 0] s_axis_input_tready;
  wire [7 : 0] s_axis_input_tlast;
  wire [7 : 0] m_axis_output_tdata[7 : 0];
  wire [7 : 0] m_axis_output_tvalid;
  wire [7 : 0] m_axis_output_tlast;
  reg [7 : 0] m_axis_output_tready;
  wire [7 : 0] m_axis_stat_tdata[7 : 0];
  wire [7 : 0] m_axis_stat_tvalid;
  reg [7 : 0] m_axis_stat_tready;
  wire [7 : 0] event_s_ctrl_tdata_invalid;
 
  reg valid_mask;
  reg [2:0] state;
  reg [2:0] state_next;
 
  reg valid_tmp_1;
  reg eop_tmp_1;
 

  assign s_axis_input_tdata[0] = de_fec_data_in[7 : 0];
  assign s_axis_input_tdata[1] = de_fec_data_in[15 : 8];
  assign s_axis_input_tdata[2] = de_fec_data_in[23 : 16];
  assign s_axis_input_tdata[3] = de_fec_data_in[31 : 24];
  assign s_axis_input_tdata[4] = de_fec_data_in[39 : 32];
  assign s_axis_input_tdata[5] = de_fec_data_in[47 : 40];
  assign s_axis_input_tdata[6] = de_fec_data_in[55 : 48];
  assign s_axis_input_tdata[7] = de_fec_data_in[63 : 56];
  assign s_axis_input_tvalid = {8{de_fec_data_in_valid}};
  assign s_axis_input_tlast = {8{de_fec_data_in_eop}};
 
  reg de_fec_data_out_sop_reg;
  reg [63:0] de_fec_data_out_reg;
  reg de_fec_data_out_eop_reg;
  reg de_fec_data_out_valid_reg;
  integer cnt;

  assign de_fec_data_out_sop = de_fec_data_out_sop_reg;
  assign de_fec_data_out = de_fec_data_out_reg;
  assign de_fec_data_out_eop = de_fec_data_out_eop_reg;
  assign de_fec_data_out_valid = de_fec_data_out_valid_reg;
 
 
  always @(posedge clk_otu) begin 
    if (rst_otu) begin 
      de_fec_data_out_sop_reg <= 0;
      de_fec_data_out_reg <= 64'h0;
      de_fec_data_out_eop_reg <= 0;
      de_fec_data_out_valid_reg <= 0;
    end 
    else begin 
        valid_tmp_1 <= m_axis_output_tvalid[7];
        de_fec_data_out_reg <= {
          m_axis_output_tdata[7],
          m_axis_output_tdata[6],
          m_axis_output_tdata[5],
          m_axis_output_tdata[4],
          m_axis_output_tdata[3],
          m_axis_output_tdata[2],
          m_axis_output_tdata[1],
          m_axis_output_tdata[0]
        };
        de_fec_data_out_valid_reg <= m_axis_output_tvalid[7];
        de_fec_data_out_eop_reg <= m_axis_output_tlast[7];
        de_fec_data_out_sop_reg <= !valid_tmp_1 && m_axis_output_tvalid[7];
      end 
    end
 
 
  genvar I;
  generate
    for (I = 0; I < 8; I = I + 1) begin : rs_dec
      rs_decoder rs_dec (
          .aclk(clk_otu),  
          .aresetn(!rst_otu),  
          .s_axis_input_tdata(s_axis_input_tdata[I]),  // input wire [7 : 0] s_axis_input_tdata
          .s_axis_input_tvalid(s_axis_input_tvalid[I]),  // input wire s_axis_input_tvalid
          .s_axis_input_tready(s_axis_input_tready[I]),  // output wire s_axis_input_tready
          .s_axis_input_tlast(s_axis_input_tlast[I]),  // input wire s_axis_input_tlast
          .m_axis_output_tdata(m_axis_output_tdata[I]),  // output wire [7 : 0] m_axis_output_tdata
          .m_axis_output_tvalid(m_axis_output_tvalid[I]),  // output wire m_axis_output_tvalid
          .m_axis_output_tlast(m_axis_output_tlast[I]),  // output wire m_axis_output_tlast 
          .m_axis_output_tready(8'hFF),//(m_axis_output_tready[I]),                      // input wire m_axis_output_tready 
          .m_axis_stat_tdata(m_axis_stat_tdata[I]),  // output wire [7 : 0] m_axis_stat_tdata
          .m_axis_stat_tvalid(m_axis_stat_tvalid[I]),  // output wire m_axis_stat_tvalid
          .m_axis_stat_tready(8'hFF),//(m_axis_stat_tready[I]),                          // input wire m_axis_stat_tready 
          .event_s_input_tlast_missing(event_s_input_tlast_missing[I]),        // output wire event_s_input_tlast_missing
          .event_s_input_tlast_unexpected(event_s_input_tlast_unexpected[I]),  // output wire event_s_input_tlast_unexpected 
          .event_s_ctrl_tdata_invalid(event_s_ctrl_tdata_invalid[I])          // output wire event_s_ctrl_tdata_invalid
      );
    end
  endgenerate

endmodule                                                    
*/                                      
 
