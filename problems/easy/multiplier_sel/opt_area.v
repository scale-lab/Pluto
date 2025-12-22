// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input clk, sel,
    input [7:0] a1, b1, a2, b2,
    output reg [15:0] result
);
    wire [7:0] mux_a = sel ? a1 : a2;
    wire [7:0] mux_b = sel ? b1 : b2;
    
    always @(posedge clk)
        result <= mux_a * mux_b;  
endmodule