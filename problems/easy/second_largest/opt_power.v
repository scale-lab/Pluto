// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter DATA_WIDTH = 32
) (
  input logic clk,
  input logic resetn,
  input logic [DATA_WIDTH-1:0] din,
  output logic [DATA_WIDTH-1:0] dout
);
  logic [DATA_WIDTH-1:0] largest;

  always_ff @(posedge clk) begin
    if (~resetn) begin
      largest <= 0;
      dout <= 0;
    end else begin
      if (din > largest) begin
        dout <= largest;
        largest <= din;
      end else if (din > dout) begin
        dout <= din;
      end
    end
  end

endmodule