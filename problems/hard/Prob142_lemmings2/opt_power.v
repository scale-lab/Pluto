// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire clk,
  input  wire areset,
  input  wire bump_left,
  input  wire bump_right,
  input  wire ground,
  output wire walk_left,
  output wire walk_right,
  output wire aaah
);

  localparam [1:0] WL=2'b00, WR=2'b01, FALLL=2'b10, FALLR=2'b11;

  reg  [1:0] state, next;

  always @* begin
    case (state)
      WL:     next = ground ? (bump_left  ? WR    : WL)    : FALLL;
      WR:     next = ground ? (bump_right ? WL    : WR)    : FALLR;
      FALLL:  next = ground ? WL : FALLL;
      default:
              next = ground ? WR : FALLR;
    endcase
  end

  wire ce = (next != state);

  always @(posedge clk or posedge areset) begin
    if (areset)
      state <= WL;
    else if (ce)
      state <= next;
  end

  assign walk_left  = ~state[1] & ~state[0];
  assign walk_right = ~state[1] &  state[0];
  assign aaah       =  state[1];

endmodule
