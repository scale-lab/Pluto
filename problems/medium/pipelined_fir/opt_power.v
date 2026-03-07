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

    always @(posedge clk ) begin
        if (rst) begin
            x1 <= 0;
            x2 <= 0;
            x3 <= 0;
            y <= 0;
        end else begin
            x3 <= x2;
            x2 <= x1;
            x1 <= x;

            y <= ($signed(x) <<< 1) +                    // h0 = 2
                 ($signed(x1) + ($signed(x1) <<< 1)) +   // h1 = 3
                 ($signed(x2)) +                         // h2 = 1
                 ($signed(x3) <<< 2);                    // h3 = 4
        end
    end
endmodule
