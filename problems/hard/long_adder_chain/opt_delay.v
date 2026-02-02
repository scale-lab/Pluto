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

  reg signed [31:0] s10, s11, s12, s13, s14, s15, s16, s17;
  reg               v1;


  reg signed [31:0] s20, s21, s22, s23;
  reg               v2;


  reg signed [31:0] s30, s31;
  reg               v3;


  reg signed [31:0] s40;
  reg               v4;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      v1 <= 1'b0; v2 <= 1'b0; v3 <= 1'b0; v4 <= 1'b0;
      s10 <= 0; s11 <= 0; s12 <= 0; s13 <= 0; s14 <= 0; s15 <= 0; s16 <= 0; s17 <= 0;
      s20 <= 0; s21 <= 0; s22 <= 0; s23 <= 0;
      s30 <= 0; s31 <= 0;
      s40 <= 0;
      out_valid <= 1'b0;
      y <= 0;
    end else begin
      v1 <= in_valid;
      if (in_valid) begin
        s10 <= $signed(x0)  + $signed(x1);
        s11 <= $signed(x2)  + $signed(x3);
        s12 <= $signed(x4)  + $signed(x5);
        s13 <= $signed(x6)  + $signed(x7);
        s14 <= $signed(x8)  + $signed(x9);
        s15 <= $signed(x10) + $signed(x11);
        s16 <= $signed(x12) + $signed(x13);
        s17 <= $signed(x14) + $signed(x15);
      end

      v2 <= v1;
      if (v1) begin
        s20 <= s10 + s11;
        s21 <= s12 + s13;
        s22 <= s14 + s15;
        s23 <= s16 + s17;
      end

      v3 <= v2;
      if (v2) begin
        s30 <= s20 + s21;
        s31 <= s22 + s23;
      end

      v4 <= v3;
      if (v3) begin
        s40 <= s30 + s31;
      end

      out_valid <= v4;
      if (v4) begin
        y <= s40;
      end
    end
  end
endmodule
