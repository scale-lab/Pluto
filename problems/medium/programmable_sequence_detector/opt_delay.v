// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire       clk,
  input  wire       resetn, 
  input  wire [4:0] init,
  input  wire       din,
  output reg        seen
);
  reg  [4:0] cur;
  reg  [4:0] target;

  wire [4:0] next_cur = {cur[3:0], din};


  wire e0_d = ~(next_cur[0] ^ target[0]);
  wire e1_d = ~(next_cur[1] ^ target[1]);
  wire e2_d = ~(next_cur[2] ^ target[2]);
  wire e3_d = ~(next_cur[3] ^ target[3]);
  wire e4_d = ~(next_cur[4] ^ target[4]);

  reg  e0_q, e1_q, e2_q, e3_q, e4_q;

  wire g0 = e0_q & e1_q;        
  wire g1 = e2_q & e3_q;     
  wire seen_raw = (g0 & g1) & e4_q;

  always @(posedge clk) begin
    if (!resetn) begin
      cur    <= 5'b0;           
      target <= init;         
      {e0_q,e1_q,e2_q,e3_q,e4_q} <= 5'b0;
      seen   <= 1'b0;
    end else begin
      cur    <= next_cur;
      e0_q   <= e0_d;
      e1_q   <= e1_d;
      e2_q   <= e2_d;
      e3_q   <= e3_d;
      e4_q   <= e4_d;
      seen   <= seen_raw;        
    end
  end
endmodule
