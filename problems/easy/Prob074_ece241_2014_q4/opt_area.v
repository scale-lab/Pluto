// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input x,
  output z
);

  reg s0 = 0;
  reg s1 = 0;
  reg s2 = 0;

  always @(posedge clk) begin
    s0 <= s0 ^ x;        
    s1 <= ~s1 & x;       
    s2 <= ~s2 | x;      
  end

  assign z = ~(s0 | s1 | s2);

endmodule