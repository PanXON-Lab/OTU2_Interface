`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: BUPT
// Engineer: Bitao Pan
// 
// Create Date: 2024/02/23 15:36:58
// Design Name: 
// Module Name: FEC_top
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


module FEC_top 
(
    //input clk_odu;
    input clk_otu,
    //input rst_odu;
    input rst_otu,
    
    input  [63:0] fec_data_in,
    input         fec_data_in_sop,
    input         fec_data_in_eop,
    input         fec_data_in_valid,
    input         bypass_FEC, 

    output        reg[63:0] fec_data_out,
    output        reg fec_data_out_sop,
    output        reg fec_data_out_eop,
    output        reg fec_data_out_valid
);

//parameter FEC_or_DeFEC;  

reg  [63:0] fec_data_in_reg;
reg         fec_data_in_sop_reg;
reg         fec_data_in_eop_reg;
reg         fec_data_in_valid_reg;
 
wire [7 : 0] event_s_input_tlast_missing;
wire [7 : 0] event_s_input_tlast_unexpected;
reg [7 : 0] s_axis_input_tdata [7:0];
reg [7 : 0] s_axis_input_tvalid;
wire [7 : 0] s_axis_input_tready;
reg [7 : 0] s_axis_input_tlast;
wire [7 : 0] m_axis_output_tdata [7 : 0] ;
wire [7 : 0] m_axis_output_tvalid;
wire [7 : 0] m_axis_output_tlast;
 
reg eop_tmp_1;  
    
 always@(clk_otu) begin
    if ( rst_otu ) begin
        fec_data_in_reg <= 64'd0;
        fec_data_in_sop_reg <= 1'b0;
        fec_data_in_eop_reg <= 1'b0;
        fec_data_in_valid_reg <= 1'b0; end
    else begin
        fec_data_in_reg <= fec_data_in;
        fec_data_in_sop_reg <= fec_data_in_sop;
        fec_data_in_eop_reg <= fec_data_in_eop;
        fec_data_in_valid_reg <= fec_data_in_valid; end
 end
 reg rst_ctrl;
 reg rst_active;
 always @(posedge clk_otu) begin 
    if ( rst_otu || (|event_s_input_tlast_unexpected[7:0]) ) begin //|| (|event_s_input_tlast_missing[7:0]) || (|event_s_input_tlast_unexpected[7:0])
         rst_ctrl <= 1'b1;
    end  
    else if( rst_active  ) rst_ctrl <= 1'b0;
 end 
 
  always @(posedge clk_otu) begin 
    if ( rst_ctrl ) begin
        if( & s_axis_input_tready[7:0] ) begin
            if(~fec_data_in_sop_reg && fec_data_in_sop)  rst_active <= 1'b1; else rst_active <= 1'b0;
        end
        else rst_active <= 1'b0; 
    end  
    else rst_active <= 1'b1; 
  end    
  always @(posedge clk_otu) begin 
    if (rst_otu ) begin  
        s_axis_input_tvalid <= 8'h00;
        s_axis_input_tlast <=  8'h00;
    end 
    else  begin  
        s_axis_input_tdata[7] <= fec_data_in_reg[7 : 0];
        s_axis_input_tdata[6] <= fec_data_in_reg[15 : 8];
        s_axis_input_tdata[5] <= fec_data_in_reg[23 : 16];
        s_axis_input_tdata[4] <= fec_data_in_reg[31 : 24];
        s_axis_input_tdata[3] <= fec_data_in_reg[39 : 32];
        s_axis_input_tdata[2] <= fec_data_in_reg[47 : 40];
        s_axis_input_tdata[1] <= fec_data_in_reg[55 : 48];
        s_axis_input_tdata[0] <= fec_data_in_reg[63 : 56];   
        if(rst_active) begin  s_axis_input_tvalid <={8{fec_data_in_valid_reg}};
                       s_axis_input_tlast <=  {8{fec_data_in_eop_reg}};   end
        else           begin  s_axis_input_tvalid <= 1'b0;
                       s_axis_input_tlast <=  1'b0;   end      
    end 
  end             
 

always@(posedge clk_otu)begin
    if(rst_otu) begin 
        fec_data_out_sop   <= 1'b0;
        fec_data_out_eop   <= 1'b0;
        fec_data_out_valid <= 1'b0;
        fec_data_out  <= 64'd0;
    end
    else begin
    eop_tmp_1 <= m_axis_output_tlast[7]; 
    fec_data_out_sop   <=   (bypass_FEC)? fec_data_in_sop : (eop_tmp_1 && !m_axis_output_tlast[7]);
    fec_data_out_eop   <=   (bypass_FEC)? fec_data_in_eop : m_axis_output_tlast[7];
    fec_data_out_valid <=   (bypass_FEC)? fec_data_in_valid : m_axis_output_tvalid[7]; 
    fec_data_out     <= (bypass_FEC)? fec_data_in : {m_axis_output_tdata[0],m_axis_output_tdata[1],m_axis_output_tdata[2],m_axis_output_tdata[3],
                         m_axis_output_tdata[4],m_axis_output_tdata[5],m_axis_output_tdata[6],m_axis_output_tdata[7]};
    end
end
 
genvar I;
   generate
      for (I = 0; I < 8; I = I + 1)
      begin: rs_enc
         rs_encoder rs_enc (
            .aclk(clk_otu),                                                      // input wire aclk
            .aresetn(~rst_otu),
            .s_axis_input_tdata(s_axis_input_tdata[I]),                          // input wire [7 : 0] s_axis_input_tdata
            .s_axis_input_tvalid(s_axis_input_tvalid[I]),                        // input wire s_axis_input_tvalid
            .s_axis_input_tready(s_axis_input_tready[I]),                        // output wire s_axis_input_tready
            .s_axis_input_tlast(s_axis_input_tlast[I]),                          // input wire s_axis_input_tlast
            .m_axis_output_tdata(m_axis_output_tdata[I]),                        // output wire [7 : 0] m_axis_output_tdata
            .m_axis_output_tvalid(m_axis_output_tvalid[I]),                      // output wire m_axis_output_tvalid
            .m_axis_output_tlast(m_axis_output_tlast[I]),                        // output wire m_axis_output_tlast
            .event_s_input_tlast_missing(event_s_input_tlast_missing[I]),        // output wire event_s_input_tlast_missing
            .event_s_input_tlast_unexpected(event_s_input_tlast_unexpected[I])  // output wire event_s_input_tlast_unexpected
         );
      end
   endgenerate 
endmodule
