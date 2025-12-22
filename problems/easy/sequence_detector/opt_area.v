// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input resetn,
  input din,
  output wire dout
);

    reg [2:0] pattern;
    
    always @(posedge clk) begin
        if (!resetn) begin
            pattern <= 3'b000;
        end else begin
            pattern <= {pattern[1:0], din};
        end
    end
    
    assign dout = (pattern == 3'b101) & ~din;
    
endmodule