// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter int N=512) (
  input  wire         clk,
  input  wire         load,
  input  wire [N-1:0] data,
  output reg  [N-1:0] q
);
  wire [N-1:0] q_next = (q >> 1) ^ (q << 1);  
  always @(posedge clk) q <= load ? data : q_next;
endmodule
