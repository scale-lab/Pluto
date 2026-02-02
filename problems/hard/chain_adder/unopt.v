// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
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
    wire signed [31:0] t1 = x1 + (x1 <<< 1);                  // 3x
    wire signed [31:0] t2 = x2 + (x2 <<< 2);                  // 5x
    wire signed [31:0] t3 = x3 + (x3 <<< 1) + (x3 <<< 2);     // 7x
    wire signed [31:0] t4 = x4 + (x4 <<< 3);                  // 9x
    wire signed [31:0] t5 = x5 + (x5 <<< 1) + (x5 <<< 3);     // 11x
    wire signed [31:0] t6 = x6 + (x6 <<< 2) + (x6 <<< 3);     // 13x
    wire signed [31:0] t7 = x7 + (x7 <<< 1) + (x7 <<< 2) + (x7 <<< 3); // 15x

    wire signed [31:0] sum_long =
        (((((((t0 + t1) + t2) + t3) + t4) + t5) + t6) + t7);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out_valid <= 1'b0;
            y         <= '0;
        end else begin
            out_valid <= in_valid;
            if (in_valid) y <= sum_long;
        end
    end
endmodule
