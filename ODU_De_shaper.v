`timescale 1ns / 1ps

 
module ODU_De_shaper(
        input  clk_otu_rx,  //   
        input  rst,  //  
        input  Rx_Aligned,  //
        input  Rx_Align_per_frame,  //
        output clk_otu_rx_half,  // 
        
        input  [63:0] GT_aligned_in,
        
        output  reg[63:0] de_fec_data_0,
        output  reg[63:0] de_fec_data_1,
        output  reg[1:0]   de_fec_data_sop,
        output  reg[1:0]   de_fec_data_eop,
        output  reg[1:0]   de_fec_data_valid
    );
    
reg [7:0] cnt_rx_data;
reg [7:0] cnt_rx_data_1;

reg[1:0]   de_fec_data_sop_t;
reg[1:0]   de_fec_data_eop_t;

reg clk_otu_rx_half_r ; 

assign clk_otu_rx_half = clk_otu_rx_half_r;
 
always@(posedge clk_otu_rx)begin
    if(Rx_Aligned && Rx_Align_per_frame) clk_otu_rx_half_r <= 1'b1;
    else clk_otu_rx_half_r <= ~clk_otu_rx_half_r;
end

always@(posedge clk_otu_rx)begin
    de_fec_data_sop <= de_fec_data_sop_t;
    de_fec_data_eop <= de_fec_data_eop_t;
end
 
always@(posedge clk_otu_rx)begin
    if(rst)begin  //RST_OTU_Port
        de_fec_data_0 <= 64'h0F0F0F0F0F0F0F0F;
        de_fec_data_1 <= 64'h0F0F0F0F0F0F0F0F;
        de_fec_data_sop_t <= 2'b00;
        de_fec_data_eop_t <= 2'b00;
        de_fec_data_valid <= 2'b00;
        cnt_rx_data <= 8'd0;  
        cnt_rx_data_1 <= 8'd0;  
    end
    else begin   
        if(Rx_Aligned) 
          if(clk_otu_rx_half_r)  
            if( cnt_rx_data < 8'd254 ) begin
                if(Rx_Align_per_frame) cnt_rx_data <= 1'b0; else cnt_rx_data <= cnt_rx_data + 1;
                de_fec_data_0 <= GT_aligned_in; 
                de_fec_data_valid[0] <= 1'b1;
            end
            else begin 
                cnt_rx_data <= 8'd0;
                de_fec_data_0 <= GT_aligned_in; 
                de_fec_data_valid[0] <= 1'b1;  
            end
          else
            if( cnt_rx_data_1 < 8'd254 ) begin
                if(Rx_Align_per_frame) cnt_rx_data_1 <= 1'b0; else cnt_rx_data_1 <= cnt_rx_data_1 + 1;
                de_fec_data_1 <= GT_aligned_in; de_fec_data_valid[1] <= 1'b1;
            end
            else begin 
                cnt_rx_data_1 <= 8'd0;
                de_fec_data_1 <= GT_aligned_in; de_fec_data_valid[1] <= 1'b1;
            end     
                   
        else begin cnt_rx_data <= 8'd0; cnt_rx_data_1 <= 8'd0; de_fec_data_valid  <= 2'b00; end
        
        if( cnt_rx_data == 8'd0 && Rx_Aligned ) de_fec_data_sop_t[0] <= 1'b1; 
        else de_fec_data_sop_t[0] <= 1'b0; 
        
        if( cnt_rx_data == 8'd254 && Rx_Aligned ) de_fec_data_eop_t[0] <= 1'b1; 
        else de_fec_data_eop_t[0] <= 1'b0; 
        
        if( cnt_rx_data_1 == 8'd0 && Rx_Aligned ) de_fec_data_sop_t[1] <= 1'b1; 
        else de_fec_data_sop_t[1] <= 1'b0; 
        
        if( cnt_rx_data_1 == 8'd254 && Rx_Aligned ) de_fec_data_eop_t[1] <= 1'b1; 
        else de_fec_data_eop_t[1] <= 1'b0;
    
    end 
end
    
endmodule  
