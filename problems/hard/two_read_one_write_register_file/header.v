// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter DATA_WIDTH = 32
)(
    input  wire clk,
    input  wire resetn,
    input  wire [DATA_WIDTH-1:0] din,
    input  wire [4:0] wad1,
    input  wire [4:0] rad1,
    input  wire [4:0] rad2,
    input  wire wen1,
    input  wire ren1,
    input  wire ren2,
    output reg [DATA_WIDTH-1:0] dout1,
    output reg [DATA_WIDTH-1:0] dout2,
    output reg collision
);