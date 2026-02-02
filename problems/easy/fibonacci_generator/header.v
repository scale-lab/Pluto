// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter int DATA_WIDTH = 32
) (
  input  wire                   clk,
  input  wire                   resetn,
  output logic [DATA_WIDTH-1:0] out,
  output logic                  valid
);