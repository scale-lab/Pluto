// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire       clk,
  input  wire       rst,   
  input  wire       a,
  output reg  [2:0] q
);
  always @(posedge clk) begin
    if (rst) begin
      q <= 3'b000;
    end else begin
      case (q)
        3'b000: q <= a ? 3'b100 : 3'b001;
        3'b001: q <= a ? 3'b100 : 3'b010;
        3'b010: q <= a ? 3'b100 : 3'b011;
        3'b011: q <= a ? 3'b100 : 3'b100;
        3'b100: q <= a ? 3'b100 : 3'b101;
        3'b101: q <= a ? 3'b100 : 3'b110;
        3'b110: q <= a ? 3'b100 : 3'b000;
        default: q <= 3'b100; 
      endcase
    end
  end
endmodule
