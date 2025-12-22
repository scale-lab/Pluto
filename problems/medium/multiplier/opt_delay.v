// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input        clk,
    input        rst,
    input  [7:0] a,
    input  [7:0] b,
    output reg [15:0] out
);
    reg [15:0] pp0, pp1, pp2, pp3, pp4, pp5, pp6, pp7;
    always @(posedge clk) begin
        if (rst) begin
            pp0 <= 0; pp1 <= 0; pp2 <= 0; pp3 <= 0;
            pp4 <= 0; pp5 <= 0; pp6 <= 0; pp7 <= 0;
        end else begin
            pp0 <= b[0] ? (a << 0) : 16'd0;
            pp1 <= b[1] ? (a << 1) : 16'd0;
            pp2 <= b[2] ? (a << 2) : 16'd0;
            pp3 <= b[3] ? (a << 3) : 16'd0;
            pp4 <= b[4] ? (a << 4) : 16'd0;
            pp5 <= b[5] ? (a << 5) : 16'd0;
            pp6 <= b[6] ? (a << 6) : 16'd0;
            pp7 <= b[7] ? (a << 7) : 16'd0;
        end
    end

    reg [15:0] s01, s23, s45, s67;
    always @(posedge clk) begin
        if (rst) begin
            s01 <= 0; s23 <= 0; s45 <= 0; s67 <= 0;
        end else begin
            s01 <= pp0 + pp1;
            s23 <= pp2 + pp3;
            s45 <= pp4 + pp5;
            s67 <= pp6 + pp7;
        end
    end

    reg [15:0] sum_low, sum_high;
    always @(posedge clk) begin
        if (rst) begin
            sum_low <= 0;
            sum_high <= 0;
        end else begin
            sum_low  <= s01 + s23;
            sum_high <= s45 + s67;
        end
    end

    always @(posedge clk) begin
        if (rst)
            out <= 0;
        else
            out <= sum_low + sum_high;
    end

endmodule


