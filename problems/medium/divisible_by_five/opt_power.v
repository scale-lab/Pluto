// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input resetn,
  input din,
  output logic dout
);

  localparam logic [2:0] MOD0 = 3'd0;
  localparam logic [2:0] MOD1 = 3'd1;
  localparam logic [2:0] MOD2 = 3'd2;
  localparam logic [2:0] MOD3 = 3'd3;
  localparam logic [2:0] MOD4 = 3'd4;

  logic [2:0] state;
  logic [2:0] next_state;

  wire self_loop = (~state[2] & ~state[1] & ~state[0] & ~din) |
                   ( state[2] & ~state[1] & ~state[0] &  din);
  wire ce = ~self_loop;

  always_ff @(posedge clk ) begin
    if(!resetn) state <= MOD0;
    else if (ce) state <= next_state;
  end

  always_comb begin
    unique case ({state, din})
      4'b0000: next_state = MOD0; // 0 -> 0
      4'b0001: next_state = MOD1; // 0 -> 1
      4'b0010: next_state = MOD2; // 1 -> 2
      4'b0011: next_state = MOD3; // 1 -> 3
      4'b0100: next_state = MOD4; // 2 -> 4
      4'b0101: next_state = MOD0; // 2 -> 0
      4'b0110: next_state = MOD1; // 3 -> 1
      4'b0111: next_state = MOD2; // 3 -> 2
      4'b1000: next_state = MOD3; // 4 -> 3
      4'b1001: next_state = MOD4; // 4 -> 4
      default: next_state = MOD0;
    endcase
  end

  assign dout = (state == MOD0);

endmodule
