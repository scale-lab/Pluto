// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [3:0] intermediate [0:15]; 

  genvar i;
  generate
    for (i = 0; i < 16; i = i + 1) begin : gen_first_level
      assign intermediate[i] = in[i*64 + {sel[3:0], 2'b00} +: 4];
    end
  endgenerate

  assign out = intermediate[sel[7:4]];

endmodule