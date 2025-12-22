// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input clk,
    input rst,
    input signed [7:0] in_0,
    output reg signed [15:0] out
);
    wire signed [15:0] x_squared = in_0 * in_0;
    wire signed [15:0] minus_x   = -in_0;
    wire signed [15:0] result    = x_squared + minus_x - 16'sd6;

    always @(posedge clk) begin
        if (rst)
            out <= 16'sd0;
        else
            out <= result;
    end
endmodule
