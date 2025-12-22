// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire       do_sub,        
  input  wire [7:0] a,
  input  wire [7:0] b,
  output reg  [7:0] out,
  output reg        result_is_zero
);
  wire [7:0] b_x = b ^ {8{do_sub}}; 
  wire       cin = do_sub;

  wire [7:0] sum;
  wire       cout;

  kogge_stone_8 u_ksa (
    .a   (a),
    .b   (b_x),
    .cin (cin),
    .sum (sum),
    .cout(cout)
  );

  always @* begin
    out             = sum;
    result_is_zero  = ~|sum;       
  end
endmodule

module kogge_stone_8 (
  input  wire [7:0] a,
  input  wire [7:0] b,
  input  wire       cin,
  output wire [7:0] sum,
  output wire       cout
);
  wire [7:0] p0 = a ^ b;
  wire [7:0] g0 = a & b;

  wire [7:0] p1, g1;
  assign p1[0] = p0[0];              assign g1[0] = g0[0];
  assign p1[1] = p0[1] & p0[0];      assign g1[1] = g0[1] | (p0[1] & g0[0]);
  assign p1[2] = p0[2] & p0[1];      assign g1[2] = g0[2] | (p0[2] & g0[1]);
  assign p1[3] = p0[3] & p0[2];      assign g1[3] = g0[3] | (p0[3] & g0[2]);
  assign p1[4] = p0[4] & p0[3];      assign g1[4] = g0[4] | (p0[4] & g0[3]);
  assign p1[5] = p0[5] & p0[4];      assign g1[5] = g0[5] | (p0[5] & g0[4]);
  assign p1[6] = p0[6] & p0[5];      assign g1[6] = g0[6] | (p0[6] & g0[5]);
  assign p1[7] = p0[7] & p0[6];      assign g1[7] = g0[7] | (p0[7] & g0[6]);

  wire [7:0] p2, g2;
  assign p2[0] = p1[0];              assign g2[0] = g1[0];
  assign p2[1] = p1[1];              assign g2[1] = g1[1];
  assign p2[2] = p1[2] & p1[0];      assign g2[2] = g1[2] | (p1[2] & g1[0]);
  assign p2[3] = p1[3] & p1[1];      assign g2[3] = g1[3] | (p1[3] & g1[1]);
  assign p2[4] = p1[4] & p1[2];      assign g2[4] = g1[4] | (p1[4] & g1[2]);
  assign p2[5] = p1[5] & p1[3];      assign g2[5] = g1[5] | (p1[5] & g1[3]);
  assign p2[6] = p1[6] & p1[4];      assign g2[6] = g1[6] | (p1[6] & g1[4]);
  assign p2[7] = p1[7] & p1[5];      assign g2[7] = g1[7] | (p1[7] & g1[5]);

  wire [7:0] p3, g3;
  assign p3[0] = p2[0];              assign g3[0] = g2[0];
  assign p3[1] = p2[1];              assign g3[1] = g2[1];
  assign p3[2] = p2[2];              assign g3[2] = g2[2];
  assign p3[3] = p2[3];              assign g3[3] = g2[3];
  assign p3[4] = p2[4] & p2[0];      assign g3[4] = g2[4] | (p2[4] & g2[0]);
  assign p3[5] = p2[5] & p2[1];      assign g3[5] = g2[5] | (p2[5] & g2[1]);
  assign p3[6] = p2[6] & p2[2];      assign g3[6] = g2[6] | (p2[6] & g2[2]);
  assign p3[7] = p2[7] & p2[3];      assign g3[7] = g2[7] | (p2[7] & g2[3]);

  wire [8:0] c;
  assign c[0] = cin;
  assign c[1] = g3[0] | (p3[0] & cin);
  assign c[2] = g3[1] | (p3[1] & cin);
  assign c[3] = g3[2] | (p3[2] & cin);
  assign c[4] = g3[3] | (p3[3] & cin);
  assign c[5] = g3[4] | (p3[4] & cin);
  assign c[6] = g3[5] | (p3[5] & cin);
  assign c[7] = g3[6] | (p3[6] & cin);
  assign c[8] = g3[7] | (p3[7] & cin);

  assign sum  = p0 ^ c[7:0];
  assign cout = c[8];
endmodule
