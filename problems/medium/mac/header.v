// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter W = 16
)(
    input              clk,
    input              rst,
    input              start,
    input      [W-1:0] A1, A2, A3, A4,
    input      [W-1:0] B1, B2, B3, B4,
    output reg [2*W+1:0] Z,
    output reg         done
);