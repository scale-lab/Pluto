// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  clk,
  input  areset,       
  input  bump_left,
  input  bump_right,
  input  ground,
  output walk_left,
  output walk_right,
  output aaah
);
  localparam [1:0] WL=2'b00, WR=2'b01, FALLL=2'b10, FALLR=2'b11;

  reg [1:0] state, next;

  always @* begin
    case (state)
      WL   : next = ground ? (bump_left  ? WR   : WL)   : FALLL;
      WR   : next = ground ? (bump_right ? WL   : WR)   : FALLR;
      FALLL: next = ground ? WL : FALLL;
      FALLR: next = ground ? WR : FALLR;
      default: next = WL;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) state <= WL;
    else        state <= next;
  end


  assign aaah       = state[1];
  assign walk_left  = ~state[1] & ~state[0];
  assign walk_right = ~state[1] &  state[0];

endmodule
