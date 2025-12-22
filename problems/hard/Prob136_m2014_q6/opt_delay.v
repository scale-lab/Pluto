// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input reset,
  input w,
  output z
);

  reg [2:0] state;
  
  wire [2:0] next_state = reset ? 3'd0 :
    (state == 3'd0) ? (w ? 3'd0 : 3'd1) :  
    (state == 3'd1) ? (w ? 3'd3 : 3'd2) : 
    (state == 3'd2) ? (w ? 3'd3 : 3'd4) : 
    (state == 3'd3) ? (w ? 3'd0 : 3'd5) :  
    (state == 3'd4) ? (w ? 3'd3 : 3'd4) :  
    (state == 3'd5) ? (w ? 3'd3 : 3'd2) :  
    3'dx;

  always @(posedge clk)
    state <= next_state;

  assign z = (state == 3'd4) | (state == 3'd5);

endmodule