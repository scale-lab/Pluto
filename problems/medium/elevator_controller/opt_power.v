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

  logic [1:0] next_state;
  wire ce = (state != next_state);

  always_ff @(posedge clk) begin
    if (reset) state <= IDLE;
    else if (ce) state <= next_state;
  end

  always_comb begin
    case (state)
      IDLE: begin
        if (up_request) next_state = MOVING_UP;
        else if (down_request) next_state = MOVING_DOWN;
        else next_state = IDLE;
      end

      MOVING_UP:  begin
        if (up_request) next_state = MOVING_UP;
        else next_state = IDLE;
      end

      MOVING_DOWN:  begin
        if (down_request) next_state = MOVING_DOWN;
        else next_state = IDLE;
      end

      default: next_state = IDLE;
    endcase
  end
endmodule