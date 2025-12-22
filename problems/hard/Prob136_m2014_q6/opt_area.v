// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input reset,
  input w,
  output z
);

  parameter [2:0] A = 3'b000,  
                  B = 3'b001,  
                  C = 3'b011,  
                  D = 3'b010,  
                  E = 3'b110,  
                  F = 3'b111;  

  reg [2:0] state;
  reg [2:0] next_state;
  wire state_will_change;

  always_comb begin
    case (state)
      A: next_state = w ? A : B;
      B: next_state = w ? D : C;  
      C: next_state = w ? D : E;
      D: next_state = w ? A : F;
      E: next_state = w ? D : E;
      F: next_state = w ? D : C;
      default: next_state = A;
    endcase
  end

  assign state_will_change = (next_state != state);

  always @(posedge clk) begin
    if (reset)
      state <= A;
    else if (state_will_change) 
      state <= next_state;
  end

  assign z = state[2]; 

endmodule
