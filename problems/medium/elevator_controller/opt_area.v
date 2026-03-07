// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input clk, reset,
    input up_request, down_request,
    output reg [1:0] state
);

  localparam IDLE = 0;
  localparam MOVING_UP = 1;
  localparam MOVING_DOWN = 2;

  wire [1:0] next_state;

  wire s1 = state[1];
  wire s0 = state[0];
  wire up = up_request;
  wire dn = down_request;

  assign next_state[0] = (~s1) & up;
  assign next_state[1] = (~s0) & dn & ~(~s1 & up);

  always_ff @(posedge clk) begin
    if (reset) state <= IDLE;
    else state <= next_state;
  end

endmodule