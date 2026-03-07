// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter integer NUM_DIV = 6  
) (
    input  wire clk,
    input  wire rst_n,     
    output reg  clk_div
);
    localparam integer HALF = NUM_DIV/2;
    localparam integer CNTW = (HALF <= 2) ? 1 : $clog2(HALF);
    localparam [CNTW-1:0] RELOAD = HALF-1;

    generate
        if (HALF == 1) begin : G_DIV2
            always @(posedge clk or negedge rst_n) begin
                if (!rst_n)
                    clk_div <= 1'b0;
                else
                    clk_div <= ~clk_div;
            end
        end else begin : G_DIVN
            reg  [CNTW-1:0] cnt;
            wire term = ~|cnt;

            always @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    cnt     <= RELOAD;
                    clk_div <= 1'b0;
                end else if (term) begin
                    cnt     <= RELOAD;
                    clk_div <= ~clk_div;
                end else begin
                    cnt <= cnt - 1'b1;
                end
            end
        end
    endgenerate

endmodule
