// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter int N = 512
)(
  input  wire         clk,
  input  wire         load,
  input  wire [N-1:0] data,
  output reg  [N-1:0] q
);
  wire [N-1:0] q_l = {q[N-2:0], 1'b0};  
  wire [N-1:0] q_r = {1'b0, q[N-1:1]};  

  wire [N-1:0] t_or   = q | q_l;                
  wire [N-1:0] t_all3 = q_r & q & q_l;   
  wire [N-1:0] q_next = t_or & ~t_all3;   

  always @(posedge clk) begin
    q <= load ? data : q_next;
  end
endmodule
