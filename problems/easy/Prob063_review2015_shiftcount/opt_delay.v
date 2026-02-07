// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input shift_ena,
  input count_ena,
  input data,
  output reg [3:0] q
);

  always @(posedge clk) begin
    reg [3:0] next_q;

    if (shift_ena) begin
      next_q = { q[2:0], data };  
    end else if (count_ena) begin
      next_q = q - 1'b1;        
    end else begin
      next_q = q;             
    end
    
    q <= next_q;
  end

endmodule