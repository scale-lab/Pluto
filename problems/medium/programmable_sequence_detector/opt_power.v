// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire       clk,
  input  wire       resetn,     
  input  wire [4:0] init,
  input  wire       din,
  output reg        seen
);
  reg  [4:0] cur;
  reg  [4:0] target;
  wire [4:0] next_cur = {cur[3:0], din};
  wire       seen_next = ~|(next_cur ^ target); 

  always @(posedge clk) begin
    if (!resetn) begin
      cur    <= 5'b0;     
      target <= init;   
      seen   <= 1'b0;
    end else begin
      cur  <= next_cur;
      seen <= seen_next;   
    end
  end
endmodule

