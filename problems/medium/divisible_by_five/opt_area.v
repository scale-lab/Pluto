// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  clk,
  input  resetn,
  input  din,
  output logic dout
);

  logic [2:0] state;
  logic [3:0] t;

  always_comb begin
    t = {state, din};
  end

  always_ff @(posedge clk) begin
    if (!resetn)
      state <= 3'd0;
    else if (t >= 4'd5)
      state <= t - 4'd5;
    else
      state <= t[2:0];
  end

  assign dout = ~|state;

endmodule