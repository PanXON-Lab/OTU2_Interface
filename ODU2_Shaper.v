`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/07/29 13:47:26
// Design Name: 
// Module Name: ODU2_Shaper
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


module ODU2_Shaper(
        input rst_sys,
        input  clk_otu_tx,  //  
        output clk_otu_tx_half,  // 
        input  [63:0] odu_data_in,
        input        odu_data_in_sop,
        input        odu_data_in_eop,
        input        odu_data_in_valid,
        
        output  reg[63:0] odu_data_shaper_0,
        output  reg[63:0] odu_data_shaper_1,
        output   [1:0]   odu_data_sop_shaper,
        output   [1:0]   odu_data_eop_shaper,
        output  reg[1:0]   odu_data_valid_shaper
    );

reg clk_otu_tx_half_r;
reg valid_0;
reg valid_1;
reg [7:0] cnt_0  ;
reg [7:0] cnt_1  ;
reg [1:0] odu_eop_shaper;
assign clk_otu_tx_half = clk_otu_tx_half_r;

always@(posedge clk_otu_tx)begin
    if(rst_sys) clk_otu_tx_half_r <= 1'b1;
    else clk_otu_tx_half_r <= ~clk_otu_tx_half_r;
end

always@(posedge clk_otu_tx)begin 
    if(rst_sys)begin
        odu_data_shaper_0 <= 64'd0;
        odu_data_shaper_1 <= 64'd0;
        odu_data_valid_shaper <= 2'b00;
        odu_eop_shaper <= 2'b00; 
        valid_0 <= 1'b0; 
        valid_1 <= 1'b0; 
        cnt_0 <= 8'd0 ;
        cnt_1 <= 8'd0 ;
    end
    
    else 
    if(clk_otu_tx_half_r) begin
        valid_0 <= odu_data_valid_shaper [0]; 
        if(odu_data_in_valid) begin
            if(odu_data_sop_shaper [0]) cnt_0 <= 'd0; else  cnt_0 <= cnt_0 + 1;
            odu_data_shaper_0 <= odu_data_in;
            odu_data_valid_shaper [0]  <= odu_data_in_valid;      
            end 
        else begin
            odu_data_shaper_0 <= 64'd0;
            odu_data_valid_shaper [0]  <= 1'b0;   
        end   
        if(cnt_0 == 'd236)  odu_eop_shaper [0] <= 1'b1; else  odu_eop_shaper [0] <= 1'b0;                 
    end
    else begin
        valid_1 <= odu_data_valid_shaper [1];
        if(odu_data_in_valid) begin
            if(odu_data_sop_shaper [1]) cnt_1 <= 'd0; else  cnt_1 <= cnt_1 + 1;
            odu_data_shaper_1 <= odu_data_in;
            odu_data_valid_shaper [1]  <= odu_data_in_valid;      
            end  
        else begin
            odu_data_shaper_1 <= 64'd0;
            odu_data_valid_shaper [1]  <= 1'b0;    
        end    
        if(cnt_1 == 'd236)  odu_eop_shaper [1] <= 1'b1; else  odu_eop_shaper [1] <= 1'b0;                   
    end
end  

assign odu_data_eop_shaper = odu_eop_shaper;    
    
assign odu_data_sop_shaper [1]  = ~valid_1 && odu_data_valid_shaper [1] ;  

assign odu_data_sop_shaper [0]  = ~valid_0 && odu_data_valid_shaper [0] ;  
        
endmodule
