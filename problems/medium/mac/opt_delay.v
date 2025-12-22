// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter int W = 16
)(
    input              clk,
    input              rst,   
    input              start, 
    input      [W-1:0] A1, A2, A3, A4,
    input      [W-1:0] B1, B2, B3, B4,
    output reg [2*W+1:0] Z, 
    output reg         done   
);
    reg [W-1:0] A1_s0, A2_s0, A3_s0, A4_s0;
    reg [W-1:0] B1_s0, B2_s0, B3_s0, B4_s0;

    reg v0, v1, v2, v3;

    reg [2*W-1:0] p1_s1, p2_s1, p3_s1, p4_s1;

    reg [2*W:0] s1_s2, s2_s2;  

    wire [2*W+1:0] s_final = s1_s2 + s2_s2;

    always @(posedge clk) begin
        if (rst) begin
            A1_s0 <= '0; A2_s0 <= '0; A3_s0 <= '0; A4_s0 <= '0;
            B1_s0 <= '0; B2_s0 <= '0; B3_s0 <= '0; B4_s0 <= '0;

            p1_s1 <= '0; p2_s1 <= '0; p3_s1 <= '0; p4_s1 <= '0;
            s1_s2 <= '0; s2_s2 <= '0;

            v0 <= 1'b0; v1 <= 1'b0; v2 <= 1'b0; v3 <= 1'b0;
            Z  <= '0;
            done <= 1'b0;
        end else begin
            v0 <= start;
            v1 <= v0;
            v2 <= v1;
            v3 <= v2;

            if (start) begin
                A1_s0 <= A1; A2_s0 <= A2; A3_s0 <= A3; A4_s0 <= A4;
                B1_s0 <= B1; B2_s0 <= B2; B3_s0 <= B3; B4_s0 <= B4;
            end

            p1_s1 <= A1_s0 * B1_s0;
            p2_s1 <= A2_s0 * B2_s0;
            p3_s1 <= A3_s0 * B3_s0;
            p4_s1 <= A4_s0 * B4_s0;
            s1_s2 <= p1_s1 + p2_s1;
            s2_s2 <= p3_s1 + p4_s1;

            Z    <= s_final;
            done <= v3;  
        end
    end
endmodule
