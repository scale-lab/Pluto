// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        in_valid,
    input  wire signed [16*8-1:0] x_flat,
    output reg         out_valid,
    output reg signed [31:0] y
);
    wire signed [15:0] x0 = x_flat[16*0 +: 16];
    wire signed [15:0] x1 = x_flat[16*1 +: 16];
    wire signed [15:0] x2 = x_flat[16*2 +: 16];
    wire signed [15:0] x3 = x_flat[16*3 +: 16];
    wire signed [15:0] x4 = x_flat[16*4 +: 16];
    wire signed [15:0] x5 = x_flat[16*5 +: 16];
    wire signed [15:0] x6 = x_flat[16*6 +: 16];
    wire signed [15:0] x7 = x_flat[16*7 +: 16];

    wire signed [15:0] x0g = in_valid ? x0 : 16'sd0;
    wire signed [15:0] x1g = in_valid ? x1 : 16'sd0;
    wire signed [15:0] x2g = in_valid ? x2 : 16'sd0;
    wire signed [15:0] x3g = in_valid ? x3 : 16'sd0;
    wire signed [15:0] x4g = in_valid ? x4 : 16'sd0;
    wire signed [15:0] x5g = in_valid ? x5 : 16'sd0;
    wire signed [15:0] x6g = in_valid ? x6 : 16'sd0;
    wire signed [15:0] x7g = in_valid ? x7 : 16'sd0;

    wire signed [31:0] t0 = x0g;
    wire signed [31:0] t1 = x1g + (x1g <<< 1);
    wire signed [31:0] t2 = x2g + (x2g <<< 2);
    wire signed [31:0] t3 = x3g + (x3g <<< 1) + (x3g <<< 2);
    wire signed [31:0] t4 = x4g + (x4g <<< 3);
    wire signed [31:0] t5 = x5g + (x5g <<< 1) + (x5g <<< 3);
    wire signed [31:0] t6 = x6g + (x6g <<< 2) + (x6g <<< 3);
    wire signed [31:0] t7 = x7g + (x7g <<< 1) + (x7g <<< 2) + (x7g <<< 3);

    reg signed [31:0] s10, s11, s12, s13;
    reg               v1;

    reg signed [31:0] s20, s21;
    reg               v2;

    reg signed [31:0] s30;
    reg               v3;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            v1 <= 1'b0; v2 <= 1'b0; v3 <= 1'b0;
            s10 <= '0; s11 <= '0; s12 <= '0; s13 <= '0;
            s20 <= '0; s21 <= '0;
            s30 <= '0;
            out_valid <= 1'b0;
            y <= '0;
        end else begin
            v1 <= in_valid;
            if (in_valid) begin
                s10 <= t0 + t1;
                s11 <= t2 + t3;
                s12 <= t4 + t5;
                s13 <= t6 + t7;
            end

            v2 <= v1;
            if (v1) begin
                s20 <= s10 + s11;
                s21 <= s12 + s13;
            end

            v3 <= v2;
            if (v2) begin
                s30 <= s20 + s21;
            end

            out_valid <= v3;
            if (v3) y <= s30;
        end
    end
endmodule
