// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input signed [7:0] in_0,
    output reg signed [15:0] out
);
  localparam ARRAY_SIZE = 2**7;
  logic [15:0] fib_seq [0:ARRAY_SIZE];

  assign fib_seq[0] = 'd0;
  assign fib_seq[1] = 'd1;
  assign fib_seq[2] = 'd1; 

  generate
    for (genvar i = 3; i < ARRAY_SIZE; i++) begin
      assign fib_seq[i] = fib_seq[i-1] + fib_seq[i-2];
    end
  endgenerate 

  assign out = (in_0[7] == 1'b1) ? '0 : fib_seq[in_0];

endmodule
