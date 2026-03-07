// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  logic signed [15:0] in_0,
  output logic signed [ 7:0] out
);

  wire        valid = ~in_0[15];
  wire [14:0] din_u = in_0[14:0];

  wire [7:0] s [14:0];
  genvar i;

  assign s[14] = (valid && din_u[14]) ? 8'd14 : 8'd0;

  generate
    for (i = 0; i < 14; i++) begin : gen_enc
      assign s[i] = (valid && din_u[i] && ~(|din_u[14:i+1])) ? i[7:0] : 8'd0;
    end
  endgenerate

  wire [7:0] t0 = s[0]  | s[1];
  wire [7:0] t1 = s[2]  | s[3];
  wire [7:0] t2 = s[4]  | s[5];
  wire [7:0] t3 = s[6]  | s[7];
  wire [7:0] t4 = s[8]  | s[9];
  wire [7:0] t5 = s[10] | s[11];
  wire [7:0] t6 = s[12] | s[13];
  wire [7:0] t7 = s[14];

  wire [7:0] u0 = t0 | t1;
  wire [7:0] u1 = t2 | t3;
  wire [7:0] u2 = t4 | t5;
  wire [7:0] u3 = t6 | t7;

  wire [7:0] v0 = u0 | u1;
  wire [7:0] v1 = u2 | u3;

  assign out = v0 | v1;

endmodule