// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input clk,
    input [7:0] in,
    output reg out
);
    always @(posedge clk) begin
        out <= ^in;  
    end
endmodule
