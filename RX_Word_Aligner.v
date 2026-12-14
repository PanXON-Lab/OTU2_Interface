`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: BUPT 
// Engineer: Bitao Pan
// 
// Create Date: 2023/05/08 23:59:53
// Design Name: 
// Module Name: RX_Word_Aligner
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


module `timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: BUPT 
// Engineer: Bitao Pan
// 
// Create Date: 2023/05/08 23:59:53
// Design Name: 
// Module Name: RX_Word_Aligner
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


module RX_Word_Aligner# (
  parameter D_WIDTH = 64,
  parameter MATCH_WORDS = 48'hf6f6f6f62828

)( 
  input  wire         sys_reset_all_in,
  input  wire         gt_rx_usrclk2,
  input  wire         gt_rx_active,
  input  wire         SOF,
  output reg         Rx_Aligned,
  output reg         Rx_Align_per_frame,
  input  wire [D_WIDTH - 1 : 0]  gt_rxdata_in,
  output reg  [D_WIDTH - 1 : 0]  gt_rxdata_slip_out 
);

  function integer match_position ;
      input [0:63] data_in;
      reg[31:0] n; 
      begin
           for(n = 0; n < 64; n=n+1 ) begin 
                if(data_in[n]) match_position = n ;
           end
      end
  endfunction

  wire rx_slip_reset_int = sys_reset_all_in || ~gt_rx_active;
  wire rx_slip_reset_sync;
  
  //localparam integer slipcnt = 4; // 

  (* DONT_TOUCH = "TRUE" *)
  reset_synchronizer reset_synchronizer_inst (
    .clk_in  (gt_rx_usrclk2),
    .rst_in  (rx_slip_reset_int),
    .rst_out (rx_slip_reset_sync)
  );
  
  reg [D_WIDTH - 1 : 0] rx_data_meta_1;
  reg [D_WIDTH - 1 : 0] rx_data_meta_2;
  wire [D_WIDTH - 1 : 0] rx_data_buf[0 : D_WIDTH-1];
  wire [D_WIDTH - 1 : 0] rx_data_sliped;
  
  reg [D_WIDTH - 1 : 0] rx_data_buf_t[0 : D_WIDTH-1];
  reg [D_WIDTH - 1 : 0] rx_data_buf_t1[0 : D_WIDTH-1];
  assign rx_data_buf[0] = rx_data_meta_1;
   
  assign rx_data_sliped = (word_aligned_t == 1'b1) ?  rx_data_buf_t1[match_pos] : rx_data_meta_1; //{D_WIDTH{1'b0}}; //rx_data_buf
  //assign rx_data_sliped = rx_data_buf[4] ; //{D_WIDTH{1'b0}}; //rx_data_buf
  //word_aligned;
  
  integer match_cnt ;
  integer match_pos ; 
  (* DONT_TOUCH = "TRUE" *) reg [0 : D_WIDTH-1] word_aligned ;
  (* DONT_TOUCH = "TRUE" *) reg word_aligned_t ;
  
  always @(posedge gt_rx_usrclk2) begin
    if (rx_slip_reset_sync) begin 
      gt_rxdata_slip_out <= {D_WIDTH{1'b0}};
      Rx_Aligned <= 1'b0; 
      Rx_Align_per_frame <= 1'b0; 
      word_aligned_t <= 1'b0;
      match_pos <= 0; end
    else begin 
      gt_rxdata_slip_out <= rx_data_sliped; 
      Rx_Align_per_frame <= |word_aligned;  
      if(|word_aligned) begin
            match_pos <= match_position(word_aligned);
            word_aligned_t <= 1'b1;
            Rx_Aligned <= 1'b1;
      end
      
     end    
  end

  always @(posedge gt_rx_usrclk2) begin
     rx_data_meta_1 <= gt_rxdata_in;
     rx_data_meta_2 <= rx_data_meta_1;
     //rx_data_buf_t[0] <= rx_data_buf[0];  
  end

  genvar K;
   generate
      for (K = 0; K <= D_WIDTH-1; K = K + 1)
      begin: data_match 
            always @(posedge gt_rx_usrclk2) begin
                if(rx_slip_reset_sync) word_aligned[K] <= 1'b0 ;
                else
                    if(rx_data_buf[K][47:0] == MATCH_WORDS) word_aligned[K] <= 1'b1; //63:16
                    else word_aligned[K] <= 1'b0;
                
                rx_data_buf_t1[K] <= rx_data_buf_t[K];
                rx_data_buf_t [K] <= rx_data_buf [K];
            end   
      end
   endgenerate
   
   (* DONT_TOUCH = "TRUE" *)
   genvar I;
   generate
      for (I = 1; I <= D_WIDTH-1; I = I + 1)
      begin: data_slip
      
//            always @(posedge gt_rx_usrclk2) begin
//                rx_data_buf_t[I] <= rx_data_buf[I];
//            end  
          
           data_slip 
           # (
                 .D_WIDTH (D_WIDTH),
                 .slip_cnt (I)

           )data_slip_inst
           (
                .data_in(rx_data_meta_1),
                .data_in_pre(rx_data_meta_2),
                .data_out(rx_data_buf[I])
           );
           
      end
   endgenerate


endmodule
# (
  parameter D_WIDTH = 64,
  parameter MATCH_WORDS = 48'hf6f6f6f62828

)( 
  input  wire         sys_reset_all_in,
  input  wire         gt_rx_usrclk2,
  input  wire         gt_rx_active,
  input  wire         SOF,
  output reg         Rx_Aligned,
  output reg         Rx_Align_per_frame,
  input  wire [D_WIDTH - 1 : 0]  gt_rxdata_in,
  output reg  [D_WIDTH - 1 : 0]  gt_rxdata_slip_out 
);

  function integer match_position ;
      input [0:63] data_in;
      reg[31:0] n; 
      begin
           for(n = 0; n < 64; n=n+1 ) begin 
                if(data_in[n]) match_position = n ;
           end
      end
  endfunction

  wire rx_slip_reset_int = sys_reset_all_in || ~gt_rx_active;
  wire rx_slip_reset_sync;
  
  //localparam integer slipcnt = 4; // 

  (* DONT_TOUCH = "TRUE" *)
  reset_synchronizer reset_synchronizer_inst (
    .clk_in  (gt_rx_usrclk2),
    .rst_in  (rx_slip_reset_int),
    .rst_out (rx_slip_reset_sync)
  );
  
  reg [D_WIDTH - 1 : 0] rx_data_meta_1;
  reg [D_WIDTH - 1 : 0] rx_data_meta_2;
  wire [D_WIDTH - 1 : 0] rx_data_buf[0 : D_WIDTH-1];
  wire [D_WIDTH - 1 : 0] rx_data_sliped;
  
  reg [D_WIDTH - 1 : 0] rx_data_buf_t[0 : D_WIDTH-1];
  reg [D_WIDTH - 1 : 0] rx_data_buf_t1[0 : D_WIDTH-1];
  assign rx_data_buf[0] = rx_data_meta_1;
   
  assign rx_data_sliped = (word_aligned_t == 1'b1) ?  rx_data_buf_t1[match_pos] : rx_data_meta_1; //{D_WIDTH{1'b0}}; //rx_data_buf
  //assign rx_data_sliped = rx_data_buf[4] ; //{D_WIDTH{1'b0}}; //rx_data_buf
  //word_aligned;
  
  integer match_cnt ;
  integer match_pos ; 
  (* DONT_TOUCH = "TRUE" *) reg [0 : D_WIDTH-1] word_aligned ;
  (* DONT_TOUCH = "TRUE" *) reg word_aligned_t ;
  
  always @(posedge gt_rx_usrclk2) begin
    if (rx_slip_reset_sync) begin 
      gt_rxdata_slip_out <= {D_WIDTH{1'b0}};
      Rx_Aligned <= 1'b0; 
      Rx_Align_per_frame <= 1'b0; 
      word_aligned_t <= 1'b0;
      match_pos <= 0; end
    else begin 
      gt_rxdata_slip_out <= rx_data_sliped; 
      Rx_Align_per_frame <= |word_aligned;  
      if(|word_aligned) begin
            match_pos <= match_position(word_aligned);
            word_aligned_t <= 1'b1;
            Rx_Aligned <= 1'b1;
      end
      
     end    
  end

  always @(posedge gt_rx_usrclk2) begin
     rx_data_meta_1 <= gt_rxdata_in;
     rx_data_meta_2 <= rx_data_meta_1;
     //rx_data_buf_t[0] <= rx_data_buf[0];  
  end

  genvar K;
   generate
      for (K = 0; K <= D_WIDTH-1; K = K + 1)
      begin: data_match 
            always @(posedge gt_rx_usrclk2) begin
                if(rx_slip_reset_sync) word_aligned[K] <= 1'b0 ;
                else
                    if(rx_data_buf[K][47:0] == MATCH_WORDS) word_aligned[K] <= 1'b1; //63:16
                    else word_aligned[K] <= 1'b0;
                
                rx_data_buf_t1[K] <= rx_data_buf_t[K];
                rx_data_buf_t [K] <= rx_data_buf [K];
            end   
      end
   endgenerate
   
   (* DONT_TOUCH = "TRUE" *)
   genvar I;
   generate
      for (I = 1; I <= D_WIDTH-1; I = I + 1)
      begin: data_slip
      
//            always @(posedge gt_rx_usrclk2) begin
//                rx_data_buf_t[I] <= rx_data_buf[I];
//            end  
          
           data_slip 
           # (
                 .D_WIDTH (D_WIDTH),
                 .slip_cnt (I)

           )data_slip_inst
           (
                .data_in(rx_data_meta_1),
                .data_in_pre(rx_data_meta_2),
                .data_out(rx_data_buf[I])
           );
           
      end
   endgenerate


endmodule
