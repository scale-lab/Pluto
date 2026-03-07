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
  logic [1:0] state, next_state;
  always_ff @(posedge clk) begin
    if(~resetn) begin
      state <= 2'b11;
    end else begin
      state <= next_state;
    end
  end

  always_comb begin
    next_state = state;
    case(state)
      2'b0: next_state = din ? 2'b1 : 2'b0;
      2'b1: next_state = din ? 2'b0 : 2'b10;
      2'b10: next_state = din ? 2'b10 : 2'b1;
      2'b11: next_state = din ? 2'b1 : 2'b0;
    endcase
  end
  assign dout = (state == 2'b0);
endmodule