// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module multiplier_shared(
    input clk, rst,
    input [15:0] in1, in2, in3, in4,
    input [1:0] operation,
    output reg [31:0] result
);