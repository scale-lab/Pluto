// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input areset,
  input in,
  output out
);

  reg [1:0] state;

  always @(posedge clk, posedge areset) begin
    if (areset)
      state <= 2'b00; 
    else
      state <= { state[0] ? ~in : (state[1] & in), in };
  end

  assign out = (state == 2'b11); 

endmodule