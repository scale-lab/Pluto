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
  input dig,
  output reg walk_left,
  output reg walk_right,
  output reg aaah,
  output reg digging
);

  parameter WL=0, WR=1, FALLL=2, FALLR=3, DIGL=4, DIGR=5, DEAD=6;
  reg [2:0] state;
  reg [2:0] next;
  reg [4:0] fall_counter;

  always @(*) begin
    next = state;

    case (state)
      WL: begin
        if (!ground) 
          next = FALLL;
        else if (dig) 
          next = DIGL;
        else if (bump_left) 
          next = WR;
      end
      
      WR: begin
        if (!ground) 
          next = FALLR;
        else if (dig) 
          next = DIGR;
        else if (bump_right) 
          next = WL;
      end
      
      FALLL: begin
        if (ground) 
          next = (fall_counter >= 20) ? DEAD : WL;
      end
      
      FALLR: begin
        if (ground) 
          next = (fall_counter >= 20) ? DEAD : WR;
      end
      
      DIGL: begin
        if (!ground) 
          next = FALLL;
      end
      
      DIGR: begin
        if (!ground) 
          next = FALLR;
      end
      
      DEAD: begin
        next = DEAD;
      end
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      state <= WL; 
      fall_counter <= 0; 
    end else begin
      state <= next;

      if (state == FALLL || state == FALLR) begin
        if (fall_counter < 20) 
          fall_counter <= fall_counter + 1'b1;
      end else begin
        fall_counter <= 0; 
      end
    end
  end

  always @(*) begin
    walk_left = (state == WL);
    walk_right = (state == WR);
    aaah = (state == FALLL) || (state == FALLR);
    digging = (state == DIGL) || (state == DIGR);
  end

endmodule