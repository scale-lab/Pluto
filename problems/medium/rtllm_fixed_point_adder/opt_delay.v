// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter int Q = 15,    
  parameter int N = 32
)(
  input  wire [N-1:0] a,       
  input  wire [N-1:0] b,    
  output wire [N-1:0] c     
);
  localparam int M = N-1;     

  wire sa = a[N-1];
  wire sb = b[N-1];
  wire [M-1:0] ma = a[M-1:0];
  wire [M-1:0] mb = b[M-1:0];

  wire [M-1:0] sum_mag;
  wire         sum_cout_unused;
  ksa #( .W(M) ) u_add_same (
    .x   (ma),
    .y   (mb),
    .cin (1'b0),
    .sum (sum_mag),
    .cout(sum_cout_unused)
  );

  wire [M-1:0] diff_ab;
  wire         ge_ma_mb;           
  ksa #( .W(M) ) u_sub_ab (
    .x   (ma),
    .y   (~mb),
    .cin (1'b1),
    .sum (diff_ab),
    .cout(ge_ma_mb)
  );

  wire [M-1:0] diff_flip = ~diff_ab + {{M-1{1'b0}},1'b1};
  wire [M-1:0] abs_diff  = ge_ma_mb ? diff_ab : diff_flip;

  wire mags_equal = (ma == mb);

  wire s_pos_neg = mags_equal ? 1'b0 : (ge_ma_mb ? 1'b0 : 1'b1);
  wire s_neg_pos = mags_equal ? 1'b0 : (ge_ma_mb ? 1'b1 : 1'b0);

  wire same_sign = ~(sa ^ sb);

  wire [M-1:0] mag_out = same_sign ? sum_mag : abs_diff;
  wire         sgn_out = same_sign ? sa       :
                         (sa ? s_neg_pos : s_pos_neg);

  assign c = {sgn_out, mag_out};

endmodule

module ksa #(
  parameter int W = 31
)(
  input  wire [W-1:0] x,
  input  wire [W-1:0] y,
  input  wire         cin,
  output wire [W-1:0] sum,
  output wire         cout
);
  localparam int L = (W <= 1) ? 1 : $clog2(W);

  wire [W-1:0] p0 = x ^ y;
  wire [W-1:0] g0 = x & y;

  wire [W-1:0] p [0:L];
  wire [W-1:0] g [0:L];

  assign p[0] = p0;
  assign g[0] = g0;

  genvar s, i;
  generate
    for (s = 1; s <= L; s = s + 1) begin : STAGE
      localparam int GAP = (1 << (s-1));
      for (i = 0; i < W; i = i + 1) begin : CELL
        if (i >= GAP) begin
          assign g[s][i] = g[s-1][i] | (p[s-1][i] & g[s-1][i-GAP]);
          assign p[s][i] = p[s-1][i] &  p[s-1][i-GAP];
        end else begin
          assign g[s][i] = g[s-1][i];
          assign p[s][i] = p[s-1][i];
        end
      end
    end
  endgenerate

  wire [W-1:0] gL = g[L];
  wire [W-1:0] pL = p[L];

  wire [W:0] c;
  assign c[0] = cin;
  genvar k;
  generate
    for (k = 1; k <= W; k = k + 1) begin : CARRY_IN
      assign c[k] = gL[k-1] | (pL[k-1] & cin);
    end
  endgenerate

  assign sum  = p0 ^ c[W-1:0];
  assign cout = c[W];
endmodule
