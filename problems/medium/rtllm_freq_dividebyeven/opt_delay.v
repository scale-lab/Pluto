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
    localparam integer HALF = NUM_DIV / 2;
    localparam [HALF-1:0] PHASE_INIT = {{(HALF-1){1'b0}}, 1'b1};

    reg [HALF-1:0] phase;
    wire term = phase[HALF-1];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            phase   <= PHASE_INIT;
            clk_div <= 1'b0;
        end else begin
            phase <= term ? PHASE_INIT : (phase << 1);
            if (term) begin
                clk_div <= ~clk_div;
            end
        end
    end
endmodule
