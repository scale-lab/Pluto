// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input        clk,
    input        rst,
    input  [7:0] a,
    input  [7:0] b,
    output reg [15:0] out
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            out <= 16'd0;
        else
            out <= a * b;
    end
endmodule

