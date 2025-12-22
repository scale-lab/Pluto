// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input clk,
    input rst,
    input signed [7:0] in_0,
    output reg signed [23:0] out
);
    wire signed [15:0] x_squared = in_0 * in_0;
    wire signed [23:0] x_cubed   = x_squared * in_0;
    wire signed [23:0] three_x2  = 3 * x_squared;
    wire signed [23:0] three_x   = 3 * in_0;
    wire signed [23:0] one       = 24'sd1;
    wire signed [23:0] result    = x_cubed + three_x2 + three_x + one;

    always @(posedge clk) begin
        if (rst)
            out <= 24'sd0;
        else
            out <= result;
    end
endmodule
