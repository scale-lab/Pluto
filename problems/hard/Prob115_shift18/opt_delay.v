// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire        clk,
  input  wire        load,
  input  wire        ena,
  input  wire [1:0]  amount,   
  input  wire [63:0] data,
  output reg  [63:0] q
);
  wire [63:0] ll1 = {q[62:0], 1'b0};               
  wire [63:0] ll8 = {q[55:0], 8'b0};             
  wire [63:0] ra1 = {q[63],    q[63:1]};         
  wire [63:0] ra8 = {{8{q[63]}}, q[63:8]};       

  wire [63:0] size_sel_L = amount[0] ? ll8 : ll1;  
  wire [63:0] size_sel_R = amount[0] ? ra8 : ra1;  
  wire [63:0] shift_sel  = amount[1] ? size_sel_R : size_sel_L; 

  always @(posedge clk) begin
    if (load | ena) begin
      q <= load ? data : shift_sel;
    end
  end
endmodule
