// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter int DATA_WIDTH = 32
) (
  input  logic [DATA_WIDTH-1:0] din,
  output logic                  onehot
);
  localparam int P = (DATA_WIDTH <= 1) ? 1 : (1 << $clog2(DATA_WIDTH));
  localparam int L = (P == 1) ? 0 : $clog2(P);

  logic [P-1:0] v_padded;
  assign v_padded = {{(P-DATA_WIDTH){1'b0}}, din};

  logic [P-1:0] any_lvl   [0:L];
  logic [P-1:0] multi_lvl [0:L];

  assign any_lvl[0]   = v_padded;
  assign multi_lvl[0] = '0;

  genvar lvl, i;
  generate
    for (lvl = 0; lvl < L; lvl++) begin : GEN_LEVEL
      localparam int W = P >> lvl; 
      for (i = 0; i < (W >> 1); i++) begin : GEN_PAIR
        wire a_lo = any_lvl  [lvl][2*i];
        wire a_hi = any_lvl  [lvl][2*i+1];
        wire m_lo = multi_lvl[lvl][2*i];
        wire m_hi = multi_lvl[lvl][2*i+1];

        assign any_lvl  [lvl+1][i] = a_lo | a_hi;
        assign multi_lvl[lvl+1][i] = m_lo | m_hi | (a_lo & a_hi);
      end

      if ((W >> 1) < P) begin : GEN_CLEAN
        assign any_lvl  [lvl+1][P-1:(W>>1)]   = '0;
        assign multi_lvl[lvl+1][P-1:(W>>1)]   = '0;
      end
    end
  endgenerate

  wire any_final   = any_lvl  [L][0];
  wire multi_final = multi_lvl[L][0];

  assign onehot = any_final & ~multi_final;
endmodule

