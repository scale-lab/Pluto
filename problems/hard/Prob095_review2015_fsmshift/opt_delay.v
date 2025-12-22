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

  reg [2:0] count; 

  always @(posedge clk) begin
    if (reset) begin
      count <= 3'b000; 
      shift_ena <= 1'b1; 
    end else if (count < 3'b011) begin
      count <= count + 1; 
      shift_ena <= 1'b1; 
    end else begin
      shift_ena <= 1'b0; 
    end
  end

endmodule