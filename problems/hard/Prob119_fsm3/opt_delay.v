// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input in,
  input areset,
  output reg out
);

  reg [1:0] state;
  
  wire [1:0] next_lut [0:7];
  assign next_lut[0] = 2'b00;  
  assign next_lut[1] = 2'b01;  
  assign next_lut[2] = 2'b10;  
  assign next_lut[3] = 2'b01;  
  assign next_lut[4] = 2'b00; 
  assign next_lut[5] = 2'b11;
  assign next_lut[6] = 2'b10; 
  assign next_lut[7] = 2'b01;  
  
  wire [2:0] lut_addr = {state, in};
  wire [1:0] next = next_lut[lut_addr];
  
  always @(posedge clk, posedge areset) begin
    if (areset) begin
      state <= 2'b00;
      out <= 1'b0;
    end else begin
      state <= next;
      out <= (next == 2'b11);  
    end
  end

endmodule
