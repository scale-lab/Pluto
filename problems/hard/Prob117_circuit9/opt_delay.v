// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire       clk,
  input  wire       rst,   
  input  wire       a,
  output reg  [2:0] q
);
  always @(posedge clk) begin
        if (a)        q <= 3'b100;
        else if (q==3'b110) q <= 3'b000;
        else          q <= q + 3'b001;
    end

endmodule
