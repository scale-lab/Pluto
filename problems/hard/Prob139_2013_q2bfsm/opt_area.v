// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input resetn,
  input x,
  input y,
  output f,
  output g
);


  parameter A   = 4'b0000,
            B   = 4'b0001,
            S0  = 4'b0010,
            S1  = 4'b0011,
            S10 = 4'b0100,
            G1  = 4'b1100,
            G2  = 4'b1101,
            P0  = 4'b1110,
            P1  = 4'b1111;

  reg [3:0] state, next;

  always @(posedge clk) begin
    if (!resetn) state <= A;
    else state <= next;
  end

  always @(*) begin
    case (state)
      A:   next = B;
      B:   next = S0;
      S0:  next = x ? S1 : S0;
      S1:  next = x ? S1 : S10;
      S10: next = x ? G1 : S0;
      G1:  next = y ? P1 : G2;
      G2:  next = y ? P1 : P0;
      P0:  next = P0;
      P1:  next = P1;
      default: next = A;
    endcase
  end

  assign f = (state == B);
  assign g = state[3] & state[2] & ~(state[1] & ~state[0]); 

endmodule