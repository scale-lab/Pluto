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
  input  logic                  din_en,
  output logic                  dout
);

  logic [DATA_WIDTH-1:0] shift_reg;
  logic [DATA_WIDTH-1:0] shift_next;
  logic                  dout_next;

  always_comb begin
    logic [DATA_WIDTH-1:0] src_word;
    src_word  = din_en ? din : shift_reg;
    dout_next = src_word[0];
    shift_next = {1'b0, src_word[DATA_WIDTH-1:1]};
  end

  always_ff @(posedge clk or negedge resetn) begin
    if (!resetn) begin
      shift_reg <= '0;
      dout <= 1'b0;
    end else begin
      shift_reg <= shift_next;
      dout <= dout_next;
    end
  end

endmodule