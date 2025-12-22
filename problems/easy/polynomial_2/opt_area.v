// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input clk,
    input rst,
    input signed [7:0] in_0,
    output reg signed [23:0] out
);
    wire signed [8:0] x_plus_1 = in_0 + 1;  
    wire signed [23:0] cube = x_plus_1 * x_plus_1 * x_plus_1;

    always @(posedge clk) begin
        if (rst)
            out <= 24'sd0;
        else
            out <= cube;
    end
endmodule
