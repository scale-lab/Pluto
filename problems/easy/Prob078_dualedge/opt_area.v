// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  clk,
  input  d,
  output reg q
);
  reg qp, qn;       

  always @(posedge clk)
    qp <= d;

  always @(negedge clk)
    qn <= d;

  always @* 
    q <= clk ? qp : qn;
endmodule
