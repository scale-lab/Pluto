// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model
(
    input  wire              clk,
    input  wire              rst_n,   
    input  wire              enable,

    input  wire signed [3:0] in_0_0,  input  wire signed [3:0] in_0_1,
    input  wire signed [3:0] in_0_2,  input  wire signed [3:0] in_0_3,
    input  wire signed [3:0] in_1_0,  input  wire signed [3:0] in_1_1,
    input  wire signed [3:0] in_1_2,  input  wire signed [3:0] in_1_3,

    output reg  signed [31:0] out
);

    reg signed [3:0] a0,a1,a2,a3, b0,b1,b2,b3;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) {a0,a1,a2,a3,b0,b1,b2,b3} <= '0;
        else if (enable) begin
            a0 <= in_0_0;  b0 <= in_1_0;
            a1 <= in_0_1;  b1 <= in_1_1;
            a2 <= in_0_2;  b2 <= in_1_2;
            a3 <= in_0_3;  b3 <= in_1_3;
        end

    function [7:0] sq4;             
        input [3:0] x;
        reg   [3:0] absx;
        begin
            absx = x[3] ? (~x + 1'b1) : x;  
            case (absx)
                4'd0 : sq4 =  8'd0 ;
                4'd1 : sq4 =  8'd1 ;
                4'd2 : sq4 =  8'd4 ;
                4'd3 : sq4 =  8'd9 ;
                4'd4 : sq4 =  8'd16;
                4'd5 : sq4 =  8'd25;
                4'd6 : sq4 =  8'd36;
                4'd7 : sq4 =  8'd49;
                4'd8 : sq4 =  8'd64;
                default: sq4 = 8'd0;
            endcase
        end
    endfunction

    reg [7:0] sq0,sq1,sq2,sq3;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) {sq0,sq1,sq2,sq3} <= '0;
        else        begin
            sq0 <= sq4(a0 - b0);
            sq1 <= sq4(a1 - b1);
            sq2 <= sq4(a2 - b2);
            sq3 <= sq4(a3 - b3);
        end

    reg [8:0] s01, s23;             
    always @(posedge clk or negedge rst_n)
        if (!rst_n) {s01,s23} <= '0;
        else        begin
            s01 <= sq0 + sq1;       
            s23 <= sq2 + sq3;
        end

    reg signed [9:0] sum;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) sum <= '0;
        else        sum <= s01 + s23;   

    reg signed [7:0] result;           
    always @(posedge clk or negedge rst_n)
        if (!rst_n) result <= '0;
        else        result <= sum >>> 2;   

    always @(posedge clk or negedge rst_n)
        if (!rst_n) out <= 32'sd0;
        else        out <= {{24{result[7]}}, result};

endmodule
