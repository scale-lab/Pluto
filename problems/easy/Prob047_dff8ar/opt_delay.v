// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input areset,
  input [7:0] d,
  output reg [7:0] q
);

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      q <= 8'b0; 
    end else begin
      q <= d;    
    end
  end

endmodule