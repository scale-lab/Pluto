// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input signed [7:0] in_0,
  input signed [7:0] in_1,
  output signed [15:0] out
);
  wire signed [15:0] prod;

  assign prod = in_0 * in_1;
  assign out  = prod <<< 2;
endmodule
