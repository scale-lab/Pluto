// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire [63:0] A,
  input  wire [63:0] B,
  output wire [63:0] result,
  output wire        overflow
);