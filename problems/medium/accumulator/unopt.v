// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input clk, rst,
    input [7:0] x,
    output reg [15:0] out
);

    reg [15:0] acc;
    reg [1:0] count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            acc <= 0;
            count <= 0;
            out <= 0;
        end else begin
            acc <= acc + x;
            count <= count + 1;

            if (count == 2'b11) begin
                out <= acc + x;
                acc <= 0;
                count <= 0;
            end
        end
    end
endmodule
