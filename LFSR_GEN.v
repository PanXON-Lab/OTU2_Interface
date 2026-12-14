`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/09/26 15:25:14
// Design Name: 
// Module Name: LFSR_GEN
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


module LFSR_GEN(
    input  wire         clk,
    input  wire         rst,      // active-low async reset
    input  wire         MFAS_detect,      // active-low async reset  
    output wire         [63:0] prbs_out    // 640-bit PRBS output
);

reg  [63:0] prbs_out_r;
    //--------------------------------------------------------------------------
    // 16-step advance function
    // polynomial: x^16 + x^12 + x^3 + x + 1
    // feedback = s[15] ^ s[11] ^ s[2] ^ s[0]
    //--------------------------------------------------------------------------
    function [15:0] advance_16;
        input [15:0] s;
        reg [15:0] t;
        integer k;
        begin
            t = s;
            for (k = 0; k < 16; k = k + 1) begin
                t = {t[14:0], t[15] ^ t[11] ^ t[2] ^ t[0]};
            end
            advance_16 = t;
        end
    endfunction

    //--------------------------------------------------------------------------
    // 40-stage pipeline of states
    // state[0]  = current state
    // state[1]  = state after 16 steps
    // state[2]  = state after 32 steps
    // ...
    // state[39] = state after 624 steps
    //--------------------------------------------------------------------------
    wire [15:0] state [0:3];

    assign state[0] = lfsr;

    genvar g;
    generate
        for (g = 0; g < 3; g = g + 1) begin : gen_state
            assign state[g+1] = advance_16(state[g]);
        end
    endgenerate

    //--------------------------------------------------------------------------
    // LFSR state register
    //--------------------------------------------------------------------------
    reg [15:0] lfsr;

    always @(posedge clk) begin
        if (rst) begin
            lfsr <= 16'hFFFF;
        end
        else if (MFAS_detect) begin
            lfsr <= 16'hFFFF;
        end
        else begin 
            lfsr <= advance_16(state[3]);
        end
    end


    function [15:0] out_16;
        input [15:0] s;
        reg [15:0] t;
        integer k;
        begin
            t = s;
            for (k = 0; k < 16; k = k + 1) begin
                out_16[k] = t[15];
                t = {t[14:0], t[15] ^ t[11] ^ t[2] ^ t[0]};
            end
        end
    endfunction

    //--------------------------------------------------------------------------
    // Build 640-bit output from 40 blocks of 16 bits
    //--------------------------------------------------------------------------
    integer i;
    always @(*) begin
        for (i = 0; i < 4; i = i + 1) begin
            prbs_out_r[i*16 +: 16] = out_16(state[i]); //
        end
    end
    //assign prbs_out = prbs_out_r ; 
    genvar h;
    generate
        for (h = 0; h < 8; h = h + 1) begin : out_stage
            assign prbs_out [ h*8 + 7 ] = prbs_out_r [ h*8 + 0 ] ; 
            assign prbs_out [ h*8 + 6 ] = prbs_out_r [ h*8 + 1 ] ;
            assign prbs_out [ h*8 + 5 ] = prbs_out_r [ h*8 + 2 ] ;
            assign prbs_out [ h*8 + 4 ] = prbs_out_r [ h*8 + 3 ] ;
            assign prbs_out [ h*8 + 3 ] = prbs_out_r [ h*8 + 4 ] ;
            assign prbs_out [ h*8 + 2 ] = prbs_out_r [ h*8 + 5 ] ;
            assign prbs_out [ h*8 + 1 ] = prbs_out_r [ h*8 + 6 ] ;
            assign prbs_out [ h*8 + 0 ] = prbs_out_r [ h*8 + 7 ] ;
        end
    endgenerate    

endmodule
