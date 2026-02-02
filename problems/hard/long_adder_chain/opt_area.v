// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire clk,
  input  wire rst_n,
  input  wire in_valid,
  input  wire signed [16*16-1:0] x_flat,
  output reg  out_valid,
  output reg signed [31:0] y
);
  wire signed [15:0] x0  = x_flat[16*0  +:16];
  wire signed [15:0] x1  = x_flat[16*1  +:16];
  wire signed [15:0] x2  = x_flat[16*2  +:16];
  wire signed [15:0] x3  = x_flat[16*3  +:16];
  wire signed [15:0] x4  = x_flat[16*4  +:16];
  wire signed [15:0] x5  = x_flat[16*5  +:16];
  wire signed [15:0] x6  = x_flat[16*6  +:16];
  wire signed [15:0] x7  = x_flat[16*7  +:16];
  wire signed [15:0] x8  = x_flat[16*8  +:16];
  wire signed [15:0] x9  = x_flat[16*9  +:16];
  wire signed [15:0] x10 = x_flat[16*10 +:16];
  wire signed [15:0] x11 = x_flat[16*11 +:16];
  wire signed [15:0] x12 = x_flat[16*12 +:16];
  wire signed [15:0] x13 = x_flat[16*13 +:16];
  wire signed [15:0] x14 = x_flat[16*14 +:16];
  wire signed [15:0] x15 = x_flat[16*15 +:16];

  wire signed [20:0] e0  = {{5{x0[15]}},  x0};
  wire signed [20:0] e1  = {{5{x1[15]}},  x1};
  wire signed [20:0] e2  = {{5{x2[15]}},  x2};
  wire signed [20:0] e3  = {{5{x3[15]}},  x3};
  wire signed [20:0] e4  = {{5{x4[15]}},  x4};
  wire signed [20:0] e5  = {{5{x5[15]}},  x5};
  wire signed [20:0] e6  = {{5{x6[15]}},  x6};
  wire signed [20:0] e7  = {{5{x7[15]}},  x7};
  wire signed [20:0] e8  = {{5{x8[15]}},  x8};
  wire signed [20:0] e9  = {{5{x9[15]}},  x9};
  wire signed [20:0] e10 = {{5{x10[15]}}, x10};
  wire signed [20:0] e11 = {{5{x11[15]}}, x11};
  wire signed [20:0] e12 = {{5{x12[15]}}, x12};
  wire signed [20:0] e13 = {{5{x13[15]}}, x13};
  wire signed [20:0] e14 = {{5{x14[15]}}, x14};
  wire signed [20:0] e15 = {{5{x15[15]}}, x15};

  wire signed [20:0] sum21 =
    ((((((((((((((( e0 + e1) + e2) + e3) + e4) + e5) + e6) + e7) +
              e8) + e9) + e10) + e11) + e12) + e13) + e14) + e15);

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      out_valid <= 1'b0;
      y         <= 32'sd0;
    end else begin
      out_valid <= in_valid;
      if (in_valid) begin
        y <= {{(32-21){sum21[20]}}, sum21};
      end
    end
  end
endmodule
