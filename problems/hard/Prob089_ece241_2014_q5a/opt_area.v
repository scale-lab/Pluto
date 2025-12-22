// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire clk,
  input  wire areset,   
  input  wire x,
  output wire z
);

  reg sZ, sB;

  wire sB_next = x & (sB | sZ);
  wire sZ_next = (x ? ~(sZ | sB) : (sZ ^ sB));

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      sZ <= 1'b0;
      sB <= 1'b0;
    end else begin
      sZ <= sZ_next;
      sB <= sB_next;
    end
  end

  assign z = sZ;
endmodule
