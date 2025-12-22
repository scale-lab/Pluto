// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input reset,
  input in,
  output reg out
);

  parameter A = 1'b0, B = 1'b1;
  reg state;

  always @(posedge clk) begin
    if (reset) begin
      state <= B;  
      out <= 1'b1; 
    end else begin
      case (state)
        A: begin
          if (in) begin
            state <= A; 
            out <= 1'b0; 
          end else begin
            state <= B; 
            out <= 1'b1; 
          end
        end
        B: begin
          if (in) begin
            state <= B; 
            out <= 1'b1; 
          end else begin
            state <= A; 
            out <= 1'b0; 
          end
        end
      endcase
    end
  end

endmodule