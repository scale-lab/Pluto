// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  output reg walk_left,
  output reg walk_right,
  output reg aaah
);

  parameter WL = 2'b00, WR = 2'b01, FALLL = 2'b10, FALLR = 2'b11;
  reg [1:0] state, next;

  always @(*) begin
    case (state)
      WL: begin
        if (!ground)       next = FALLL; 
        else if (bump_left) next = WR;   
        else               next = WL;   
      end
      WR: begin
        if (!ground)       next = FALLR; 
        else if (bump_right) next = WL; 
        else               next = WR;   
      end
      FALLL: begin
        if (ground) next = WL;          
        else next = FALLL;   
      end
      FALLR: begin
        if (ground) next = WR;  
        else next = FALLR;            
      end
      default: next = WL;         
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) 
      state <= WL;                      
    else 
      state <= next;   
  end
  
  always @(*) begin
    walk_left = (state == WL);
    walk_right = (state == WR);
    aaah = (state == FALLL) || (state == FALLR);
  end

endmodule

