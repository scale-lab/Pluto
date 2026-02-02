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

    wire signed [31:0] t0 = x0;
    wire signed [31:0] t1 = x1 + (x1 <<< 1);
    wire signed [31:0] t2 = x2 + (x2 <<< 2);
    wire signed [31:0] t3 = x3 + (x3 <<< 1) + (x3 <<< 2);
    wire signed [31:0] t4 = x4 + (x4 <<< 3);
    wire signed [31:0] t5 = x5 + (x5 <<< 1) + (x5 <<< 3);
    wire signed [31:0] t6 = x6 + (x6 <<< 2) + (x6 <<< 3);
    wire signed [31:0] t7 = x7 + (x7 <<< 1) + (x7 <<< 2) + (x7 <<< 3);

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
            v1  <= in_valid;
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
