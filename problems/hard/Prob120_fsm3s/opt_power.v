// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  logic clk,
  input  logic in,
  input  logic reset,   
  output logic out
);
  logic x, y;   
  logic x_next, y_next;
  logic en;     

  assign y_next = in;
  assign x_next = (~in & y) | (in & x & ~y);

  wire isA = ~x & ~y;
  wire isB = ~x &  y;
  wire isC =  x & ~y;
  wire isD =  x &  y;


  assign en = (isA &  in) | (isB & ~in) | isC | isD;

  always_ff @(posedge clk) begin
    if (reset) begin
      x <= 1'b0;
      y <= 1'b0;
    end else if (en) begin
      x <= x_next;
      y <= y_next;
    end
  end

  assign out = x & y;

endmodule
