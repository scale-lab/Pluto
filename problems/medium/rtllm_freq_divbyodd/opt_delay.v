// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter integer NUM_DIV = 5
)(
    input  wire clk,
    input  wire rst_n,
    output wire clk_div
);
    localparam integer CNTW = (NUM_DIV <= 1) ? 1 : $clog2(NUM_DIV);
    localparam [CNTW-1:0] TERM = NUM_DIV - 1;
    localparam [CNTW-1:0] HALF = NUM_DIV / 2;

    reg [CNTW-1:0] cnt1;
    reg [CNTW-1:0] cnt2;
    reg            clk_div1;
    reg            clk_div2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt1     <= {CNTW{1'b0}};
            clk_div1 <= 1'b1;
        end else begin
            if (cnt1 == TERM)
                cnt1 <= {CNTW{1'b0}};
            else
                cnt1 <= cnt1 + {{(CNTW-1){1'b0}}, 1'b1};

            if (cnt1 == {CNTW{1'b0}})
                clk_div1 <= 1'b1;
            else if (cnt1 == HALF)
                clk_div1 <= 1'b0;
        end
    end

    always @(negedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt2     <= {CNTW{1'b0}};
            clk_div2 <= 1'b1;
        end else begin
            if (cnt2 == TERM)
                cnt2 <= {CNTW{1'b0}};
            else
                cnt2 <= cnt2 + {{(CNTW-1){1'b0}}, 1'b1};

            if (cnt2 == {CNTW{1'b0}})
                clk_div2 <= 1'b1;
            else if (cnt2 == HALF)
                clk_div2 <= 1'b0;
        end
    end

    assign clk_div = clk_div1 | clk_div2;
endmodule