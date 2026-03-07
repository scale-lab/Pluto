// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  logic signed [7:0] in_0,
  output logic signed [15:0] out
);
  logic signed [15:0] sq_term;
  logic signed [15:0] lin_term;

  always_comb begin : poly_eval
    sq_term  = in_0 ** 2;
    lin_term = in_0 <<< 1;
    out      = sq_term + lin_term + 16'sd1;
  end
  
endmodule
