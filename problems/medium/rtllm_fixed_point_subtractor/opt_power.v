// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter Q = 15,
  parameter N = 32
)(
  input  wire [N-1:0] a,
  input  wire [N-1:0] b,
  output wire [N-1:0] c
);
  localparam integer M = N-1;

  wire sa = a[N-1];
  wire sb = b[N-1];
  wire [M-1:0] ma = a[M-1:0];
  wire [M-1:0] mb = b[M-1:0];

  // Shared add/sub datapath:
  // same sign  -> ma - mb
  // different  -> ma + mb
  wire mode_sub = (sa == sb);
  wire [M:0] carry;
  wire [M-1:0] sumdiff;
  assign carry[0] = mode_sub;

  genvar i;
  generate
    for (i = 0; i < M; i = i + 1) begin : ADDER
      wire bx = mb[i] ^ mode_sub;
      wire p  = ma[i] ^ bx;
      wire g  = ma[i] & bx;
      assign sumdiff[i] = p ^ carry[i];
      assign carry[i+1] = g | (p & carry[i]);
    end
  endgenerate

  wire gt_mag      = (ma > mb);
  wire sum_is_zero = (sumdiff == {M{1'b0}});

  wire s_mixed = sum_is_zero ? 1'b0 : (gt_mag ? sa : ~sa);
  wire sgn_out = mode_sub ? sa : s_mixed;

  assign c = {sgn_out, sumdiff};
endmodule
