// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model #(parameter
  DATA_WIDTH = 32
) (
  input  [DATA_WIDTH-1:0] a,
  input  [DATA_WIDTH-1:0] b,
  output logic [DATA_WIDTH-1:0] a_plus_b,
  output logic [DATA_WIDTH-1:0] a_minus_b,
  output logic [DATA_WIDTH-1:0] not_a,
  output logic [DATA_WIDTH-1:0] a_and_b,
  output logic [DATA_WIDTH-1:0] a_or_b,
  output logic [DATA_WIDTH-1:0] a_xor_b
);


  logic [DATA_WIDTH-1:0] temp_sum;
  logic [DATA_WIDTH-1:0] temp_diff;
  logic [DATA_WIDTH-1:0] temp_not;
  logic [DATA_WIDTH-1:0] temp_and;
  logic [DATA_WIDTH-1:0] temp_or;
  logic [DATA_WIDTH-1:0] temp_xor;

  always_comb begin
    temp_sum = a + b;
  end

  always_comb begin
    temp_diff = a - b;
  end

  always_comb begin
    temp_not = ~a;
  end

  always_comb begin
    temp_and = a & b;
  end

  always_comb begin
    temp_or = a | b;
  end

  always_comb begin
    temp_xor = a ^ b;
  end

  assign a_plus_b = temp_sum;
  assign a_minus_b = temp_diff;
  assign not_a = temp_not;
  assign a_and_b = temp_and;
  assign a_or_b = temp_or;
  assign a_xor_b = temp_xor;

endmodule

