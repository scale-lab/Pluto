// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter integer NUM_DIV = 6  
) (
    input  wire clk,
    input  wire rst_n,     
    output reg  clk_div
);