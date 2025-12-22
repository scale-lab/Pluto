// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model(
    input clk,
    input reset,
    input condition,
    input sel,
    input  [K*DATA_WIDTH-1:0] discountA,
    input  [K*DATA_WIDTH-1:0] discountB,
    input  [K*DATA_WIDTH-1:0] discountC,
    input  [K*DATA_WIDTH-1:0] discountD,
    output  [K*DATA_WIDTH-1:0] total_discount,
    output  sell_signal
 );