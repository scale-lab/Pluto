// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter DATA_WIDTH = 32) (
  input  [DATA_WIDTH-1:0] a,
  input  [DATA_WIDTH-1:0] b,
  output logic [DATA_WIDTH-1:0] a_plus_b,
  output logic [DATA_WIDTH-1:0] a_minus_b,
  output logic [DATA_WIDTH-1:0] not_a,
  output logic [DATA_WIDTH-1:0] a_and_b,
  output logic [DATA_WIDTH-1:0] a_or_b,
  output logic [DATA_WIDTH-1:0] a_xor_b
);

  wire [DATA_WIDTH-1:0] axb = a ^ b;       
  wire [DATA_WIDTH-1:0] aab = a & b;      
  wire [DATA_WIDTH-1:0] nba = ~a;         

  wire [DATA_WIDTH:0] add_ext = {1'b0, a} + {1'b0, b};
  wire [DATA_WIDTH:0] sub_ext = {1'b0, a} + {1'b0, ~b} + {{DATA_WIDTH{1'b0}}, 1'b1};

  assign a_plus_b  = add_ext[DATA_WIDTH-1:0];
  assign a_minus_b = sub_ext[DATA_WIDTH-1:0];
  assign not_a     = nba;
  assign a_and_b   = aab;
  assign a_xor_b   = axb;

  assign a_or_b    = axb ^ aab;

endmodule
