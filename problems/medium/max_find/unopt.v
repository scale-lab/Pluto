// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input clk, rst,
    input [7:0] x0, x1, x2, x3,
    output reg [7:0] max_value
);

    reg [7:0] max01, max23;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            max01 <= 8'd0;
            max23 <= 8'd0;
        end else begin
            max01 <= (x0 > x1) ? x0 : x1;
            max23 <= (x2 > x3) ? x2 : x3;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst)
            max_value <= 8'd0;
        else
            max_value <= (max01 > max23) ? max01 : max23;
    end

endmodule