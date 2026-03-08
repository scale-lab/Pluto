// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter DATA_WIDTH = 8
) (
  input  logic                  clk,
  input  logic                  resetn,
  output logic [DATA_WIDTH-1:0] out
);

    logic [DATA_WIDTH-1:0] q;
    logic [DATA_WIDTH-1:0] gray;

    always_ff @(posedge clk) begin
        if (!resetn) begin
            q    <= {{(DATA_WIDTH-1){1'b0}}, 1'b1};
            gray <= '0;
        end else begin
            q    <= q + {{(DATA_WIDTH-1){1'b0}}, 1'b1};
            gray <= q ^ (q >> 1);
        end
    end

    assign out = gray;

endmodule