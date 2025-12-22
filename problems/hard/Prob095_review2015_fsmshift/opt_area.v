// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input reset,
  output reg shift_ena
);

  reg [1:0] counter; 

  always @(posedge clk) begin
    if (reset) begin
      counter <= 2'b00; 
      shift_ena <= 1'b1; 
    end else if (counter < 2'b11) begin
      counter <= counter + 1; 
      shift_ena <= 1'b1; 
    end else begin
      shift_ena <= 1'b0; 
    end
  end

endmodule