// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input clk, rst,
    input [7:0] x,
    output reg [15:0] y
);
    parameter signed [7:0] h0 = 8'd2, 
                          h1 = 8'd3, 
                          h2 = 8'd1, 
                          h3 = 8'd4;

    reg [7:0] x1, x2, x3;

    reg signed [15:0] m0, m1, m2, m3;

    reg signed [15:0] a1, a2;

    reg signed [15:0] y_pre;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            x1 <= 0; x2 <= 0; x3 <= 0;
            m0 <= 0; m1 <= 0; m2 <= 0; m3 <= 0;
            a1 <= 0; a2 <= 0;
            y_pre <= 0;
            y <= 0;
        end else begin
            x1 <= x;
            x2 <= x1;
            x3 <= x2;

            m0 <= $signed(h0) * $signed(x);
            m1 <= $signed(h1) * $signed(x1);
            m2 <= $signed(h2) * $signed(x2);
            m3 <= $signed(h3) * $signed(x3);

            a1 <= m0 + m1;
            a2 <= m2 + m3;

            y_pre <= a1 + a2;

            y <= y_pre;
        end
    end
endmodule
