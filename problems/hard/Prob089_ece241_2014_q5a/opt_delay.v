// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input areset,
  input x,
  output z
);

  reg [2:0] state;
  localparam A = 3'b001;
  localparam B = 3'b010;
  localparam C = 3'b100;

  always @(posedge clk, posedge areset) begin
    if (areset)
      state <= A;
    else begin
      state[0] <= state[0] & ~x;                    
      state[1] <= (state[1] & x) | (state[2] & x);  
      state[2] <= (state[0] & x) | (state[1] & ~x) | (state[2] & ~x); 
    end
  end

  assign z = state[2];

endmodule