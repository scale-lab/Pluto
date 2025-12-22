// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire [63:0] A,
  input  wire [63:0] B,
  output wire [63:0] result,
  output wire        overflow
);
  wire [63:0] y = ~B; 
  wire        cin = 1'b1;

  wire [63:0] sum;
  wire        cout;

  ksa64 u_ksa64 (
    .x    (A),
    .y    (y),
    .cin  (cin),
    .sum  (sum),
    .cout (cout)
  );

  assign result   = sum;

  assign overflow = (A[63] ^ B[63]) & (result[63] ^ A[63]);

endmodule


module ksa64 (
  input  wire [63:0] x,
  input  wire [63:0] y,
  input  wire        cin,
  output wire [63:0] sum,
  output wire        cout
);
  localparam int N       = 64;
  localparam int LEVELS  = 6;

  wire [N-1:0] p0 = x ^ y;   
  wire [N-1:0] g0 = x & y;    

  wire [N-1:0] p [0:LEVELS];
  wire [N-1:0] g [0:LEVELS];

  assign p[0] = p0;
  assign g[0] = g0;

  genvar s, i;
  generate
    for (s = 1; s <= LEVELS; s = s + 1) begin : STAGE
      localparam int GAP = (1 << (s-1));
      for (i = 0; i < N; i = i + 1) begin : CELL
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

  wire [N-1:0] gL = g[LEVELS];
  wire [N-1:0] pL = p[LEVELS];

  wire [N:0] c;
  assign c[0] = cin;
  genvar k;
  generate
    for (k = 1; k <= N; k = k + 1) begin : CARRY_IN
      assign c[k] = gL[k-1] | (pL[k-1] & cin);
    end
  endgenerate

  assign sum  = p0 ^ c[63:0];   
  assign cout = c[64];

endmodule
