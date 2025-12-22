// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input j,
  input k,
  input reset,
  output reg out
);
  
  always @(posedge clk) begin
    if (reset)
      out <= 1'b0;
    else begin
      case (out)
        1'b0: out <= j ? 1'b1 : 1'b0;
        1'b1: out <= k ? 1'b0 : 1'b1;
      endcase
    end
  end

endmodule
