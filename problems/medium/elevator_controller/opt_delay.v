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

  reg s_idle, s_up, s_down;
  wire n_idle, n_up, n_down;

  assign n_up   = (s_idle & up_request) | (s_up & up_request);
  assign n_down = (s_idle & ~up_request & down_request) | (s_down & down_request);
  assign n_idle = (s_idle & ~up_request & ~down_request) |
                  (s_up & ~up_request) |
                  (s_down & ~down_request);

  always_ff @(posedge clk) begin
    if (reset) begin
      s_idle <= 1'b1;
      s_up   <= 1'b0;
      s_down <= 1'b0;
    end else begin
      s_idle <= n_idle;
      s_up   <= n_up;
      s_down <= n_down;
    end
  end

  always_comb begin
    if (s_up) state = MOVING_UP;
    else if (s_down) state = MOVING_DOWN;
    else state = IDLE;
  end
endmodule
