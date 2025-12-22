// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  clk,
  input  areset,
  input  bump_left,
  input  bump_right,
  input  ground,
  input  dig,
  output walk_left,
  output walk_right,
  output aaah,
  output digging
);

  localparam WL=0, WR=1, FALLL=2, FALLR=3, DIGL=4, DIGR=5, DEAD=6;

  reg  [6:0] state, next;

  wire sWL    = state[WL];
  wire sWR    = state[WR];
  wire sFALLL = state[FALLL];
  wire sFALLR = state[FALLR];
  wire sDIGL  = state[DIGL];
  wire sDIGR  = state[DIGR];
  wire sDEAD  = state[DEAD];

  wire g   = ground;
  wire ng  = ~ground;
  wire d   = dig;
  wire ndb = ~dig;
  wire bl  = bump_left;
  wire br  = bump_right;

  reg [4:0] fall_counter;
  reg       fall_ge_20;  

  wire nWL    =
      (sWL    & g & ~d & ~bl) |         
      (sWR    & g & ~d &  br)  |     
      (sFALLL & g & ~fall_ge_20);          

  wire nWR    =
      (sWR    & g & ~d & ~br) |  
      (sWL    & g & ~d &  bl)  |        
      (sFALLR & g & ~fall_ge_20); 

  wire nFALLL =
      (sWL & ng) | (sDIGL & ng) | (sFALLL & ng);

  wire nFALLR =
      (sWR & ng) | (sDIGR & ng) | (sFALLR & ng);

  wire nDIGL  =
      (sWL & g & d) | (sDIGL & g);

  wire nDIGR  =
      (sWR & g & d) | (sDIGR & g);

  wire nDEAD  =
      sDEAD | ((sFALLL | sFALLR) & g & fall_ge_20);

  always @* begin
    next = 7'b0;
    next[WL]    = nWL;
    next[WR]    = nWR;
    next[FALLL] = nFALLL;
    next[FALLR] = nFALLR;
    next[DIGL]  = nDIGL;
    next[DIGR]  = nDIGR;
    next[DEAD]  = nDEAD;
  end

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      state <= 7'b0000001;   
    end else begin
      state <= next;
    end
  end

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      fall_counter <= 5'd0;
      fall_ge_20   <= 1'b0;
    end else if (sFALLL | sFALLR) begin
      if (!fall_ge_20) begin
        if (fall_counter == 5'd19) begin
          fall_counter <= 5'd20;   
          fall_ge_20   <= 1'b1;
        end else begin
          fall_counter <= fall_counter + 5'd1;
        end
      end
    end else begin
      fall_counter <= 5'd0;
      fall_ge_20   <= 1'b0;
    end
  end

  assign walk_left  = sWL;
  assign walk_right = sWR;
  assign aaah       = sFALLL | sFALLR;
  assign digging    = sDIGL  | sDIGR;

endmodule
