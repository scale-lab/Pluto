// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module fsm_shared(
    input clk, rst,
    input start,
    input [15:0] data_in,
    output reg [31:0] result,
    output reg done
);