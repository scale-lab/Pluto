// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model #(
  parameter int W = 16
) (
  input  logic signed [W-1:0]   x, a2, a1, a0,
  output logic signed [2*W:0]   y
);
  wire signed [2*W-1:0] x2       = x * x;

  wire signed [3*W-1:0] term2_w  = a2 * x2;
  wire signed [2*W:0]   term2    = term2_w[2*W:0];

  wire signed [2*W-1:0] term1_w  = a1 * x;
  wire signed [2*W:0]   term1    = {term1_w[2*W-1], term1_w};

  wire signed [2*W:0]   term0    = {{(W+1){a0[W-1]}}, a0};

  always_comb y = term2 + term1 + term0;
endmodule
