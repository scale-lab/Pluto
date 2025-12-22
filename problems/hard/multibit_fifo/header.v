// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter
    DATA_WIDTH = 8
) (
    input  wire                   clk,
    input  wire                   resetn,
    input  wire [DATA_WIDTH-1:0] din,
    input  wire                   wr,
    output logic [DATA_WIDTH-1:0] dout,
    output logic                  full,
    output logic                  empty
);