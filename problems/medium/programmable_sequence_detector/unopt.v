// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
  input  wire       clk,
  input  wire       resetn,      
  input  wire [4:0] init,       
  input  wire       din,      
  output reg        seen      
);
  reg  [4:0] cur;           
  reg  [4:0] target;         
  reg  [4:0] target_shadow;

  wire [4:0] next_cur     = {cur[3], cur[2], cur[1], cur[0], din}; 
  wire       n0           = next_cur[0];
  wire       n1           = next_cur[1];
  wire       n2           = next_cur[2];
  wire       n3           = next_cur[3];
  wire       n4           = next_cur[4];

  wire       t0 = target_shadow[0];
  wire       t1 = target_shadow[1];
  wire       t2 = target_shadow[2];
  wire       t3 = target_shadow[3];
  wire       t4 = target_shadow[4];


  wire x0 = n0 ^ t0;  wire e0 = ~x0;
  wire x1 = n1 ^ t1;  wire e1 = ~x1;
  wire x2 = n2 ^ t2;  wire e2 = ~x2;
  wire x3 = n3 ^ t3;  wire e3 = ~x3;
  wire x4 = n4 ^ t4;  wire e4 = ~x4;

  wire eq_a  = e0 & e1;      
  wire eq_b  = e2 & e3;     
  wire eq_c  = eq_a & eq_b;   
  wire eq_d  = eq_c & e4;    

  wire match_stage0 = eq_d;
  wire match_stage1 = match_stage0 & 1'b1; 
  wire seen_d       = match_stage1;

  always @(posedge clk) begin
    if (!resetn) begin
      target <= init;         
    end else begin
      target <= target;        
    end
  end

  always @(posedge clk) begin
    if (!resetn) begin
      target_shadow <= init;    
    end else begin
      target_shadow <= target; 
    end
  end

  always @(posedge clk) begin
    if (!resetn) begin
      cur <= 5'b00000;        
    end else begin
      cur <= next_cur;         
    end
  end

  always @(posedge clk) begin
    if (!resetn) begin
      seen <= 1'b0;
    end else begin
      seen <= seen_d;          
    end
  end

endmodule
