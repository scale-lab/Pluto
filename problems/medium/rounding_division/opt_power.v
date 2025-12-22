// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter DIV_LOG2  = 3,
  parameter OUT_WIDTH = 32,
  parameter IN_WIDTH  = OUT_WIDTH + DIV_LOG2
) (
  input  [IN_WIDTH-1:0]      din,
  output logic [OUT_WIDTH-1:0] dout
);

  wire [OUT_WIDTH-1:0] trunc = din[IN_WIDTH-1:DIV_LOG2];

  wire inc = din[DIV_LOG2-1] & ~(&trunc);

  assign dout = trunc + inc;

endmodule
