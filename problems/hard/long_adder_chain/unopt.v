// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model(
  input  wire clk, input wire rst_n,
  input  wire in_valid,
  input  wire signed [16*16-1:0] x_flat,
  output reg  out_valid,
  output reg signed [31:0] y
);
  wire signed [15:0] x0  = x_flat[16*0 +:16];
  wire signed [15:0] x1  = x_flat[16*1 +:16];
  wire signed [15:0] x2  = x_flat[16*2 +:16];
  wire signed [15:0] x3  = x_flat[16*3 +:16];
  wire signed [15:0] x4  = x_flat[16*4 +:16];
  wire signed [15:0] x5  = x_flat[16*5 +:16];
  wire signed [15:0] x6  = x_flat[16*6 +:16];
  wire signed [15:0] x7  = x_flat[16*7 +:16];
  wire signed [15:0] x8  = x_flat[16*8 +:16];
  wire signed [15:0] x9  = x_flat[16*9 +:16];
  wire signed [15:0] x10 = x_flat[16*10+:16];
  wire signed [15:0] x11 = x_flat[16*11+:16];
  wire signed [15:0] x12 = x_flat[16*12+:16];
  wire signed [15:0] x13 = x_flat[16*13+:16];
  wire signed [15:0] x14 = x_flat[16*14+:16];
  wire signed [15:0] x15 = x_flat[16*15+:16];

  wire signed [31:0] sum_long =
    ((((((((((((((( $signed(x0)+x1)+x2)+x3)+x4)+x5)+x6)+x7)+x8)+x9)+x10)+x11)+x12)+x13)+x14)+x15);

  always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin out_valid<=0; y<=0; end
    else begin out_valid<=in_valid; if(in_valid) y<=sum_long; end
  end
endmodule
