// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  logic clk,
  input  logic resetn,
  input  logic din,
  output logic dout
);

  logic [1:0] sample_hist;

  always_ff @(posedge clk) begin
    if (!resetn) begin
      sample_hist <= 2'b00;
    end else begin
      sample_hist <= {sample_hist[0], din};
    end
  end

  assign dout = sample_hist[0] & ~sample_hist[1];

endmodule
