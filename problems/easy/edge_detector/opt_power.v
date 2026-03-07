// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input resetn,
  input din,
  output reg dout
);
  
  reg din_prev;
  wire rise_pulse;
  assign rise_pulse = din & ~din_prev;

  always @(posedge clk) begin
    if (!resetn) begin
      din_prev <= 0;
      dout <= 0;
    end else begin
      din_prev <= din;
      dout <= rise_pulse;
    end
  end

endmodule


