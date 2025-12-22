// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter W = 16) (
    input  logic              clk,
    input  logic              resetn,
    input  logic [W-1:0]      a, b, c, d,
    output logic [2*W-1:0]    y
);
    always_ff @(posedge clk) begin
        if (!resetn) 
            y <= '0;
        else
            // All operations in one cycle: long critical path
            y <= ((a * b) + c) * d;
    end
endmodule
