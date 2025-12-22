// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input j,
  input k,
  input areset,
  output reg out
);

  always @(posedge clk, posedge areset) begin
    if (areset)
      out <= 1'b0;
    else
      out <= (j & ~out) | (~k & out);
  end

endmodule