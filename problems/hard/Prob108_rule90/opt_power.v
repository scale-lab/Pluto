// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter int N = 512) (
  input  wire         clk,
  input  wire         load,          
  input  wire [N-1:0] data,
  output reg  [N-1:0] q
);
  wire run = ~load;

  wire [N-1:0] left  = run ? {q[N-2:0], 1'b0} : {N{1'b0}}; 
  wire [N-1:0] right = run ? {1'b0, q[N-1:1]} : {N{1'b0}}; 

  wire [N-1:0] q_next = left ^ right;

  always @(posedge clk) begin
    if (load)
      q <= data;      
    else
      q <= q_next;   
  end
endmodule
