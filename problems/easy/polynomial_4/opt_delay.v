// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input wire clk,
    input wire rst,
    input signed [7:0] in_0,
    output reg signed [31:0] out
);
    reg signed [8:0] x_plus_2;

    reg signed [17:0] square;

    always @(posedge clk ) begin
        if (rst) begin
            x_plus_2 <= 0;
            square   <= 0;
            out      <= 0;
        end else begin
            x_plus_2 <= in_0 + 2;

            square <= x_plus_2 * x_plus_2;

            out <= 3 * square;
        end
    end
endmodule
