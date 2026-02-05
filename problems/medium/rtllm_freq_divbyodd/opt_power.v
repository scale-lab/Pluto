// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.

module opt_model #(
    parameter integer NUM_DIV = 5
) (
    input  wire clk,
    input  wire rst_n,
    output wire clk_div
);

    localparam integer CNTW = (NUM_DIV <= 1) ? 1 : $clog2(NUM_DIV);

    reg [CNTW-1:0] cnt1, cnt2;
    reg            clk_div1, clk_div2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            cnt1 <= '0;
        else if (cnt1 == NUM_DIV-1)
            cnt1 <= '0;
        else
            cnt1 <= cnt1 + 1'b1;
    end

    always @(negedge clk or negedge rst_n) begin
        if (!rst_n)
            cnt2 <= '0;
        else if (cnt2 == NUM_DIV-1)
            cnt2 <= '0;
        else
            cnt2 <= cnt2 + 1'b1;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            clk_div1 <= 1'b1;
        else
            clk_div1 <= (cnt1 < (NUM_DIV/2));
    end

    always @(negedge clk or negedge rst_n) begin
        if (!rst_n)
            clk_div2 <= 1'b1;
        else
            clk_div2 <= (cnt2 < (NUM_DIV/2));
    end

    assign clk_div = clk_div1 | clk_div2;

endmodule
