// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter int DATA_WIDTH = 32
) (
  input  logic                  clk,
  input  logic                  resetn,
  input  logic [DATA_WIDTH-1:0] din,
  output logic [DATA_WIDTH-1:0] dout
);

  logic [DATA_WIDTH-1:0] largest_q;
  logic [DATA_WIDTH-1:0] next_largest_q;
  logic                  second_valid_q;

  logic take_as_largest;
  logic take_as_second;

  assign take_as_largest = (din >= largest_q);
  assign take_as_second  = (din > next_largest_q);

  always_ff @(posedge clk) begin
    if (!resetn) begin
      largest_q      <= '0;
      next_largest_q <= '0;
      second_valid_q <= 1'b0;
      dout           <= '0;
    end else begin
      dout <= second_valid_q ? next_largest_q : '0;

      if (take_as_largest) begin
        next_largest_q <= largest_q;
        largest_q      <= din;
        second_valid_q <= 1'b1;
        dout           <= largest_q;
      end else if (!second_valid_q) begin
        next_largest_q <= din;
        second_valid_q <= 1'b1;
        dout           <= din;
      end else if (take_as_second) begin
        next_largest_q <= din;
        dout           <= din;
      end
    end
  end

endmodule