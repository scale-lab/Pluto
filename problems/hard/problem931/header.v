// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  wire       CLK,
    input  wire       RST_N,
    input  wire       LOAD,
    input  wire [2:0] LOAD_VAL,
    input  wire       UP_DOWN,
    input  wire       CARRY_IN,
    output reg  [2:0] Q
);