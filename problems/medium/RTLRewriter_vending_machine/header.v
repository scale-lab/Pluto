// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter int DATA_WIDTH = 64,
  parameter int K = 16
) (
  input  logic clk,
  input  logic reset,
  input  logic condition,
  input  logic sel,

  input  logic [K*DATA_WIDTH-1:0] discountA,
  input  logic [K*DATA_WIDTH-1:0] discountB,
  input  logic [K*DATA_WIDTH-1:0] discountC,
  input  logic [K*DATA_WIDTH-1:0] discountD,

  output logic sell_signal,
  output logic [K*DATA_WIDTH-1:0] total_discount
);