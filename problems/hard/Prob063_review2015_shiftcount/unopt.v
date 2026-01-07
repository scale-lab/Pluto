// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// Portions of this code are derived from:
// - VerilogEval (https://github.com/NVlabs/verilog-eval)
//   Copyright (c) 2023-2024 NVIDIA Research Projects, licensed under MIT License
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
  input clk,
  input shift_ena,
  input count_ena,
  input data,
  output reg [3:0] q
);

  always @(posedge clk) begin
    if (shift_ena)
      q <= { q[2:0], data };
    else if (count_ena)
      q <= q - 1'b1;
  end

endmodule