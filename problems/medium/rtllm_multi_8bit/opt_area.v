// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input [7:0] A,
  input [7:0] B,
  output reg [15:0] product
);

assign product = A * B; 

endmodule