// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire [63:0] A,
  input  wire [63:0] B,
  output wire [63:0] result,
  output wire        overflow
);
  localparam int W = 64;

  wire [W-1:0] X = A;
  wire [W-1:0] Y = ~B;       
  wire         Cin = 1'b1;

  wire [W:0]   C;        
  assign C[0] = Cin;

  genvar i;
  generate
    for (i = 0; i < W; i = i + 1) begin : RIPPLE
      wire px = X[i] ^ Y[i];
      assign result[i] = px ^ C[i];
      assign C[i+1]    = (X[i] & Y[i]) | (C[i] & px);
    end
  endgenerate

  assign overflow = C[63] ^ C[64];

endmodule
