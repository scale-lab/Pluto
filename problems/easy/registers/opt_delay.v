// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter W = 16) (
    input  logic              clk,
    input  logic              resetn,
    input  logic [W-1:0]      a, b, c, d,
    output logic [2*W-1:0]    y
);
    logic [2*W-1:0] mult1_reg;
    logic [2*W-1:0] add_reg;
    logic [2*W-1:0] mult2_reg;

    always_ff @(posedge clk) begin
        if (!resetn) begin
            mult1_reg <= '0;
            add_reg   <= '0;
            mult2_reg <= '0;
            y         <= '0;
        end else begin
            mult1_reg <= a * b;

            add_reg   <= mult1_reg + c;

            mult2_reg <= add_reg * d;

            y <= mult2_reg;
        end
    end
endmodule
