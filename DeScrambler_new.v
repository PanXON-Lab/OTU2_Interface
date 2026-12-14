module DeScrambler_new #(
    parameter           P_INIT_VALID = 16'hFFFF     // OTUk要求初�?�为FFFF
)(
    input               i_clk,
    input               i_rst, 
    input               aligned,
    input               aligned_per_frame, 
    input               i_descr_en,     // 解扰使能，FAS之后数据拉高
    input  [63:0]       i_descr_data,
    output [63:0]       o_descr_data,
    output reg          aligned_DS,
    output reg          aligned_per_frame_DS 


); 

///////////

reg  [63:0]            ro_descr_data;

reg  [15:0]             r_seed;

(* ASYNC_REG="true" *)reg i_descr_en_1;
(* ASYNC_REG="true" *)reg i_descr_en_2;

reg  [63:0]      i_descr_data_r;
reg              ro_descr_dataout_valid;

assign o_descr_dataout_valid = ro_descr_dataout_valid;
assign o_descr_data = ro_descr_data;

reg          aligned_DS_r;
reg          aligned_per_frame_DS_r; 


wire MFAS_detect;
wire [63:0] prbs_seq;
reg [63:0] prbs_seq_r;
wire [63:0] XOR_seq;

//assign XOR_seq = {prbs_seq [15:0], prbs_seq_r[63:16]};

LFSR_GEN lfsr_i
(
    .clk(i_clk),
    .rst(i_rst),
    .MFAS_detect(MFAS_detect),
    .prbs_out(prbs_seq)
);

assign MFAS_detect = (i_descr_data[63:16] == 48'hF6F6F6282828)? 1'b1 : 1'b0;

// 帧同步点复位LFSR为FFFF
always@(posedge i_clk ) begin
    if(i_rst) begin
        i_descr_en_1 <= 1'b0; i_descr_en_2 <= 1'b0;
    end
    else begin
        i_descr_en_1 <= i_descr_en; i_descr_en_2 <= i_descr_en_1;
    end
end

always@(posedge i_clk ) begin
    if(i_rst) begin
        ro_descr_data <= 'd0;
        ro_descr_dataout_valid <= 1'b0;
        i_descr_data_r <= 'd0;
        prbs_seq_r <= 'd0;
        aligned_DS_r <= 'd0;
        aligned_per_frame_DS_r <= 'd0;
        aligned_DS <= 'd0;
        aligned_per_frame_DS <= 'd0;        
    end
    else begin
    i_descr_data_r <= i_descr_data;

    aligned_DS_r <= aligned;
    aligned_per_frame_DS_r <= aligned_per_frame; 

    prbs_seq_r <= prbs_seq;
    if(i_descr_en_2) begin
        if(i_descr_data_r[63:16] == 48'hF6F6F6282828) begin 
            ro_descr_data[63:16] <= i_descr_data_r[63:16];           // FAS 40bit原样输出
            ro_descr_data[15:0]   <= i_descr_data_r[15:0] ^ { prbs_seq[7:0] , prbs_seq[15:8]};
            //ro_descr_dataout_valid <= 1'b1;
        end 
        else begin 
            ro_descr_data[63:16] <= i_descr_data_r[63:16] ^ { prbs_seq_r[23:16], prbs_seq_r[31:24], prbs_seq_r[39:32], prbs_seq_r[47:40], prbs_seq_r[55:48], prbs_seq_r[63:56] };
            ro_descr_data[15:0] <= i_descr_data_r[15:0]  ^  { prbs_seq[7:0] , prbs_seq[15:8]};
            //ro_descr_dataout_valid <= 1'b1;
        end
    end
    else begin 
        ro_descr_data <= i_descr_data_r;
        //ro_descr_dataout_valid <= 1'b0;
    end
        aligned_DS <= aligned_DS_r;
        aligned_per_frame_DS <= aligned_per_frame_DS_r;  
    end
end

endmodule

