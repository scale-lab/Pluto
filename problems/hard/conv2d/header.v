// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter W = 8
)(
    input  wire                     clk,
    input  wire                     rstn,
    input  wire                     in_valid,
    input  wire signed [W*9-1:0]    image,
    input  wire signed [W*4-1:0]    kernel,
    output reg                      out_valid,
    output reg  signed [16*4-1:0]   result
);
