// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input reset,
  input [7:0] d,
  output reg [7:0] q
);

  always @(negedge clk) begin
    if (reset)
      q <= 8'h34; 
    else
      q <= d; 
  end

endmodule