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
  localparam int M = N-1;          

  wire sa = a[N-1];
  wire sb = b[N-1];
  wire [M-1:0] ma = a[M-1:0];
  wire [M-1:0] mb = b[M-1:0];

  wire mode_sub = (sa == sb);

  wire [M:0]   carry;
  wire [M-1:0] sumdiff;
  assign carry[0] = mode_sub;

  genvar i;
  generate
    for (i = 0; i < M; i = i + 1) begin : ADDER
      wire bx = mb[i] ^ mode_sub;              
      wire p  = ma[i] ^ bx;               
      wire g  = ma[i] & bx;                    
      assign sumdiff[i]   = p ^ carry[i];
      assign carry[i + 1] = g | (p & carry[i]);  
    end
  endgenerate

  wire [M-1:0] mag_out = sumdiff;

  wire [M:0] borrow;
  assign borrow[0] = 1'b0;
  generate
    for (i = 0; i < M; i = i + 1) begin : CMP
      assign borrow[i+1] = ((~ma[i]) & mb[i]) | (((~ma[i]) | mb[i]) & borrow[i]);
    end
  endgenerate
  wire ge_ma_mb = ~borrow[M];            
  wire eq_mag   = ~(|(ma ^ mb));         
  wire gt_mag   = ge_ma_mb & ~eq_mag;  

  wire sum_is_zero = (sumdiff == {M{1'b0}});

  wire s_pos_neg = gt_mag ? 1'b0 : (sum_is_zero ? 1'b0 : 1'b1);
  wire s_neg_pos = gt_mag ? (sum_is_zero ? 1'b0 : 1'b1) : 1'b0;

  wire same_sign = (mode_sub == 1'b1);
  wire s_mixed   = sa ? s_neg_pos : s_pos_neg;
  wire sgn_out   = same_sign ? sa : s_mixed;

  assign c = {sgn_out, mag_out};
endmodule
