// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire        clk,
  input  wire        reset,       
  output reg  [31:0] q
);

  wire fb            = q[0];
  wire [31:0] q_shift = {fb, q[31:1]};


  wire [31:0] tap_mask = 32'h0020_0003;

  wire [31:0] q_next = q_shift ^ ({32{fb}} & tap_mask);

  always @(posedge clk) begin
    if (reset)
      q <= 32'h0000_0001;
    else
      q <= q_next;
  end

endmodule
