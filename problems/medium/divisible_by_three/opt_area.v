// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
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

  logic [1:0] state, next_state;
  logic [2:0] t;

  always_ff @(posedge clk) begin
    if (!resetn)
      state <= 2'd0;
    else
      state <= next_state;
  end

  always_comb begin
    t = {state, din};                
    next_state = (t >= 3) ? (t - 3) : t[1:0];
  end

  assign dout = ~|state;

endmodule