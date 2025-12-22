// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter int W = 16
) (
  input  logic signed [W-1:0]   x, a2, a1, a0,
  output logic signed [2*W:0]   y
);
  wire signed [2*W-1:0] t0   = a2 * x;

  wire signed [2*W-1:0] sum2 = t0 + {{W{a1[W-1]}}, a1};

  wire signed [3*W-1:0] t1_w = sum2 * x;

  wire signed [3*W-1:0] a0_w = {{(3*W - W){a0[W-1]}}, a0};
  wire signed [3*W-1:0] sum3 = t1_w + a0_w;

  assign y = sum3[2*W:0];
endmodule
