// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter int DATA_WIDTH = 32
) (
  input  logic                   clk,
  input  logic                   resetn,
  input  logic [DATA_WIDTH-1:0]  din,
  output logic [DATA_WIDTH-1:0]  dout
);

  logic [DATA_WIDTH-1:0] max_value;
  logic [DATA_WIDTH-1:0] second_max;
  logic                  have_second;

  wire din_ge_max = (din >= max_value);
  wire din_gt_second = (din > second_max);

  always_ff @(posedge clk) begin
    if (!resetn) begin
      max_value   <= '0;
      second_max  <= '0;
      have_second <= 1'b0;
      dout        <= '0;
    end else begin
      dout <= have_second ? second_max : '0;

      if (din_ge_max) begin
        second_max  <= max_value;
        max_value   <= din;
        have_second <= 1'b1;
        dout <= max_value;  
      end else if (!have_second) begin
        second_max  <= din;
        have_second <= 1'b1;
        dout        <= din;
      end else if (din_gt_second) begin
        second_max  <= din;
        dout        <= din;
      end
    end
  end

endmodule
