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
  localparam M = N-1;        

  wire sa = a[N-1];
  wire sb = b[N-1];
  wire [M-1:0] ma = a[M-1:0];
  wire [M-1:0] mb = b[M-1:0];

  wire mode_sub = sa ^ sb;

  wire [M:0]  carry;
  wire [M-1:0] sumdiff;
  assign carry[0] = mode_sub;

  genvar i;
  generate
    for (i = 0; i < M; i = i + 1) begin : ADDER
      wire bx   = mb[i] ^ mode_sub;            
      wire p    = ma[i] ^ bx;                
      wire g    = ma[i] & bx;                
      assign sumdiff[i]   = p ^ carry[0 + i];
      assign carry[i + 1] = g | (p & carry[0 + i]); 
    end
  endgenerate

  wire ge_ma_mb = carry[M];

  wire        mask = ~ge_ma_mb;
  wire [M-1:0] xored = sumdiff ^ {M{mask}};

  wire [M:0] inc_carry;
  wire [M-1:0] abs_diff;
  assign inc_carry[0] = mask;
  generate
    for (i = 0; i < M; i = i + 1) begin : INC
      assign abs_diff[i]   = xored[i] ^ inc_carry[i];
      assign inc_carry[i+1]= xored[i] & inc_carry[i];
    end
  endgenerate

  wire is_zero_mixed = (sumdiff == {M{1'b0}});

  wire [M-1:0] mag_out = (mode_sub == 1'b0) ? sumdiff    
                                             : abs_diff;   

  wire s_mixed = is_zero_mixed ? 1'b0 : (ge_ma_mb ? sa : ~sa);
  wire sgn_out = (mode_sub == 1'b0) ? sa : s_mixed;

  assign c = {sgn_out, mag_out};

endmodule
