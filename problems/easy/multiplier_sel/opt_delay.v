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
    wire [15:0] product1, product2;
    
    assign product1 = a1 * b1;
    assign product2 = a2 * b2;
    
    always @(posedge clk)
        result <= sel ? product1 : product2;  
    
endmodule