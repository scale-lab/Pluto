// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  clk,
    input  rst,
    input  signed [7:0]  in_0,
    output reg signed [31:0] out
);
    wire signed [8:0]  x_plus_2 = in_0 + 9'sd2;

    wire signed [15:0] square = x_plus_2 * x_plus_2;

    wire signed [16:0] three_square =
        $signed({1'b0, square}) +                 
        $signed({square, 1'b0});                  

    always @(posedge clk) begin
        if (rst)
            out <= 32'sd0;
        else
            out <= {{15{three_square[16]}}, three_square};
    end
endmodule
