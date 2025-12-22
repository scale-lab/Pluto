// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input wire clk,
    input wire rst,
    input signed [7:0] in_0,
    output reg signed [15:0] out
);
    reg signed [7:0] in_reg1;
    reg signed [15:0] x_squared;

    reg signed [7:0] in_reg2;
    reg signed [15:0] x_squared_reg2;
    reg signed [15:0] neg_x;

    always @(posedge clk) begin
        if (rst) begin
            in_reg1         <= 0;
            in_reg2         <= 0;
            x_squared       <= 0;
            x_squared_reg2  <= 0;
            neg_x           <= 0;
            out             <= 0;
        end else  begin
            in_reg1   <= in_0;
            x_squared <= in_0 * in_0;

            in_reg2        <= in_reg1;
            x_squared_reg2 <= x_squared;
            neg_x          <= -in_reg1;

            out <= x_squared_reg2 + neg_x - 16'sd6;
        end
    end
endmodule
