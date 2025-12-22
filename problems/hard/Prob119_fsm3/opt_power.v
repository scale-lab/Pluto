// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire clk,
  input  wire in,
  input  wire areset, 
  output wire out
);
  localparam A = 2'b00, B = 2'b01, C = 2'b10, D = 2'b11;

  reg [1:0] state, next;

  always @* begin
     case (state)
      A: next = in ? B : A;
      B: next = in ? B : C;
      C: next = in ? D : A;
      D: next = in ? B : C;
      default: next = A;
    endcase
  end

  wire state_change = (next != state);

  always @(posedge clk or posedge areset) begin
    if (areset)
      state <= A;
    else if (state_change)
      state <= next;    
  end

  assign out = (state == D);
endmodule
