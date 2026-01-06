// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  wire              clk,
    input  wire              rst,
    input  wire signed [7:0]  in_0,
    output reg  signed [23:0] out
);

    reg signed [7:0]  x_s1;
    reg signed [15:0] x2_s1;

    reg signed [23:0] x3_s2;
    reg signed [23:0] t3x_s2;
    reg signed [23:0] t3x2_s2;

    reg signed [23:0] sumA_s3;   
    reg signed [23:0] sumB_s3;   

    wire signed [23:0] x_s1_ext  = {{16{x_s1[7]}},  x_s1};
    wire signed [23:0] x2_s1_ext = {{8{x2_s1[15]}}, x2_s1};

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            x_s1   <= '0;
            x2_s1  <= '0;

            x3_s2  <= '0;
            t3x_s2 <= '0;
            t3x2_s2<= '0;

            sumA_s3<= '0;
            sumB_s3<= '0;

            out    <= '0;
        end else begin
            x_s1  <= in_0;
            x2_s1 <= $signed(in_0) * $signed(in_0);

            x3_s2  <= $signed(x2_s1) * $signed(x_s1);                  // x^3
            t3x_s2 <= (x_s1_ext <<< 1) + x_s1_ext;                     // 3x
            t3x2_s2<= (x2_s1_ext <<< 1) + x2_s1_ext;                   // 3x^2

            sumA_s3 <= x3_s2 + t3x2_s2;
            sumB_s3 <= t3x_s2 + 24'sd1;

            out <= sumA_s3 + sumB_s3;
        end
    end

endmodule
