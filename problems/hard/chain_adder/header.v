// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        in_valid,
    input  wire signed [16*8-1:0] x_flat,
    output reg         out_valid,
    output reg signed [31:0] y
);