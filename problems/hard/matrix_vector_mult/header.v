// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input wire clk,
    input wire rst,
    input signed [127:0] matrix_flat,
    input signed [31:0] vector_flat,
    output reg signed [63:0] result_flat
);