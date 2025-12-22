// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire clk,
  input  wire reset, 
  input  wire x,
  output wire z
);
  reg [2:0] s; 

  wire d2_0 = 1'b0;
  wire d1_0 = (~s[0]) & (s[1] ^ s[2]);             
  wire d0_0 = ((~s[2] & s[0]) | (s[2] & ~s[1] & ~s[0]));

  wire d2_1 = (~s[1]) & (s[2] ^ s[0]);            
  wire d1_1 = (~s[2]) &  s[1] &  s[0];        
  wire d0_1 = (~s[2]) & (~s[0]);         

  wire d2 = x & d2_1;
  wire d1 = x ? d1_1 : d1_0;
  wire d0 = x ? d0_1 : d0_0;

  wire ce = (d2 ^ s[2]) | (d1 ^ s[1]) | (d0 ^ s[0]);

  always @(posedge clk) begin
    if (reset)      s <= 3'b000;    
    else if (ce)    s <= {d2, d1, d0};
  end

  assign z = (s[2] & ~s[1] & ~s[0]) | (~s[2] & s[1] & s[0]);
endmodule
