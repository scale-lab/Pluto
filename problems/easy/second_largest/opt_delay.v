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

  // State
  logic [DATA_WIDTH-1:0] max_value;
  logic [DATA_WIDTH-1:0] second_max;
  logic                  have_second;

  wire din_gt_max    = (din > max_value);       
  wire din_gt_second = (din > second_max);       
  wire din_eq_max    = ~|(din ^ max_value);

  always_ff @(posedge clk) begin
    if (!resetn) begin
      max_value   <= '0;
      second_max  <= '0;
      have_second <= 1'b0;
    end else begin
      if (din_gt_max) begin
        second_max  <= max_value;
        max_value   <= din;
        have_second <= 1'b1;
      end else begin
      
        if ((have_second && din_gt_second) ||
            (!have_second && !din_eq_max)) begin
          second_max  <= din;
          have_second <= 1'b1;
        end
      end
    end
  end

  assign dout = second_max;

endmodule
