// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input reset,
  output reg [9:0] q
);

  always @(posedge clk) begin
    if (reset) begin
      q <= 10'd0; 
    end else if (q < 10'd999) begin
      q <= q + 10'd1; 
    end else begin
      q <= 10'd0; 
    end
  end

endmodule