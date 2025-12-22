// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  clk,
  input  resetn,   
  input  x,
  input  y,
  output f,
  output g
);
  localparam integer SA=0, SB=1, SS0=2, SS1=3, SS10=4, SG1=5, SG2=6, SP0=7, SP1=8;

  reg  [8:0] state, next;

  wire sA   = state[SA];
  wire sB   = state[SB];
  wire sS0  = state[SS0];
  wire sS1  = state[SS1];
  wire sS10 = state[SS10];
  wire sG1  = state[SG1];
  wire sG2  = state[SG2];
  wire sP0  = state[SP0];
  wire sP1  = state[SP1];

  wire nA   = 1'b0;                              
  wire nB   = sA;                         
  wire nS0  = sB | (sS0 & ~x) | (sS10 & ~x);    
  wire nS1  = (sS0 &  x) | (sS1  &  x);      
  wire nS10 =  sS1 & ~x;                     
  wire nG1  =  sS10 &  x;                    
  wire nG2  =  sG1 & ~y;                         
  wire nP0  = (sG2 & ~y) | sP0;              
  wire nP1  = (sG1 &  y) | (sG2 & y) | sP1;     

  always @* begin
    next = 9'b0;
    next[SA]   = nA;
    next[SB]   = nB;
    next[SS0]  = nS0;
    next[SS1]  = nS1;
    next[SS10] = nS10;
    next[SG1]  = nG1;
    next[SG2]  = nG2;
    next[SP0]  = nP0;
    next[SP1]  = nP1;
  end

  always @(posedge clk) begin
    if (!resetn)
      state <= 9'b000000001; 
    else
      state <= next;
  end

  assign f = sB;                   
  assign g = sG1 | sG2 | sP1;  
endmodule
