// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter W = 16
) (
  input  logic signed [W-1:0] x,a2,a1,a0,
  output logic signed [2*W:0] y
);