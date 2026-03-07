// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  logic [31:0] din,
  output logic        onehot
);

  logic [15:0] any1, mul1;
  logic [ 7:0] any2, mul2;
  logic [ 3:0] any3, mul3;
  logic [ 1:0] any4, mul4;
  logic        any5, mul5;

  genvar i;
  generate
    for (i = 0; i < 16; i = i + 1) begin : L1
      assign any1[i] = din[2*i] | din[2*i+1];
      assign mul1[i] = din[2*i] & din[2*i+1];
    end

    for (i = 0; i < 8; i = i + 1) begin : L2
      assign any2[i] = any1[2*i] | any1[2*i+1];
      assign mul2[i] = mul1[2*i] | mul1[2*i+1] | (any1[2*i] & any1[2*i+1]);
    end

    for (i = 0; i < 4; i = i + 1) begin : L3
      assign any3[i] = any2[2*i] | any2[2*i+1];
      assign mul3[i] = mul2[2*i] | mul2[2*i+1] | (any2[2*i] & any2[2*i+1]);
    end

    for (i = 0; i < 2; i = i + 1) begin : L4
      assign any4[i] = any3[2*i] | any3[2*i+1];
      assign mul4[i] = mul3[2*i] | mul3[2*i+1] | (any3[2*i] & any3[2*i+1]);
    end
  endgenerate

  assign any5   = any4[0] | any4[1];
  assign mul5   = mul4[0] | mul4[1] | (any4[0] & any4[1]);
  assign onehot = any5 & ~mul5;

endmodule