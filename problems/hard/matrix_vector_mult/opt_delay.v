// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter int DATA_WIDTH = 4
)(
    input  wire                                clk,
    input  wire                                rst,   
    input  wire signed [16*DATA_WIDTH-1:0]     matrix_flat,
    input  wire signed [ 4*DATA_WIDTH-1:0]     vector_flat,
    output reg  signed [4*2*DATA_WIDTH-1:0]    result_flat
);
    localparam int PROD_W = 2*DATA_WIDTH;      
    localparam int S1_W   = PROD_W + 1;  
    localparam int ROW_W  = PROD_W + 2;   

    reg signed [16*DATA_WIDTH-1:0] s0_mat;
    reg signed [ 4*DATA_WIDTH-1:0] s0_vec;

    always @(posedge clk) begin
        if (rst) begin
            s0_mat <= '0;
            s0_vec <= '0;
        end else begin
            s0_mat <= matrix_flat;
            s0_vec <= vector_flat;
        end
    end

    wire signed [DATA_WIDTH-1:0] m [0:15];
    wire signed [DATA_WIDTH-1:0] v [0:3];
    genvar gi;
    generate
        for (gi = 0; gi < 16; gi = gi + 1) begin : UNPACK_M
            assign m[gi] = s0_mat[gi*DATA_WIDTH +: DATA_WIDTH];
        end
        for (gi = 0; gi < 4; gi = gi + 1) begin : UNPACK_V
            assign v[gi] = s0_vec[gi*DATA_WIDTH +: DATA_WIDTH];
        end
    endgenerate

    reg signed [PROD_W-1:0] s1_p [0:15];

    integer i;
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 16; i = i + 1) s1_p[i] <= '0;
        end else begin

            s1_p[ 0] <= $signed(m[ 0]) * $signed(v[0]);
            s1_p[ 1] <= $signed(m[ 1]) * $signed(v[1]);
            s1_p[ 2] <= $signed(m[ 2]) * $signed(v[2]);
            s1_p[ 3] <= $signed(m[ 3]) * $signed(v[3]);

            s1_p[ 4] <= $signed(m[ 4]) * $signed(v[0]);
            s1_p[ 5] <= $signed(m[ 5]) * $signed(v[1]);
            s1_p[ 6] <= $signed(m[ 6]) * $signed(v[2]);
            s1_p[ 7] <= $signed(m[ 7]) * $signed(v[3]);

            s1_p[ 8] <= $signed(m[ 8]) * $signed(v[0]);
            s1_p[ 9] <= $signed(m[ 9]) * $signed(v[1]);
            s1_p[10] <= $signed(m[10]) * $signed(v[2]);
            s1_p[11] <= $signed(m[11]) * $signed(v[3]);

            s1_p[12] <= $signed(m[12]) * $signed(v[0]);
            s1_p[13] <= $signed(m[13]) * $signed(v[1]);
            s1_p[14] <= $signed(m[14]) * $signed(v[2]);
            s1_p[15] <= $signed(m[15]) * $signed(v[3]);
        end
    end

    reg signed [S1_W-1:0] s2_a0, s2_b0, s2_a1, s2_b1, s2_a2, s2_b2, s2_a3, s2_b3;

    always @(posedge clk) begin
        if (rst) begin
            s2_a0 <= '0; s2_b0 <= '0;
            s2_a1 <= '0; s2_b1 <= '0;
            s2_a2 <= '0; s2_b2 <= '0;
            s2_a3 <= '0; s2_b3 <= '0;
        end else begin
            s2_a0 <= $signed(s1_p[0]) + $signed(s1_p[1]);
            s2_b0 <= $signed(s1_p[2]) + $signed(s1_p[3]);

            s2_a1 <= $signed(s1_p[4]) + $signed(s1_p[5]);
            s2_b1 <= $signed(s1_p[6]) + $signed(s1_p[7]);

            s2_a2 <= $signed(s1_p[8]) + $signed(s1_p[9]);
            s2_b2 <= $signed(s1_p[10]) + $signed(s1_p[11]);

            s2_a3 <= $signed(s1_p[12]) + $signed(s1_p[13]);
            s2_b3 <= $signed(s1_p[14]) + $signed(s1_p[15]);
        end
    end

    reg signed [ROW_W-1:0] s3_r0, s3_r1, s3_r2, s3_r3;

    always @(posedge clk) begin
        if (rst) begin
            s3_r0 <= '0; s3_r1 <= '0; s3_r2 <= '0; s3_r3 <= '0;
        end else begin
            s3_r0 <= $signed(s2_a0) + $signed(s2_b0);
            s3_r1 <= $signed(s2_a1) + $signed(s2_b1);
            s3_r2 <= $signed(s2_a2) + $signed(s2_b2);
            s3_r3 <= $signed(s2_a3) + $signed(s2_b3);
        end
    end

    wire signed [PROD_W-1:0] r0_trunc = s3_r0[PROD_W-1:0];
    wire signed [PROD_W-1:0] r1_trunc = s3_r1[PROD_W-1:0];
    wire signed [PROD_W-1:0] r2_trunc = s3_r2[PROD_W-1:0];
    wire signed [PROD_W-1:0] r3_trunc = s3_r3[PROD_W-1:0];

    always @(posedge clk) begin
        if (rst) begin
            result_flat <= '0;
        end else begin
            result_flat <= {r3_trunc, r2_trunc, r1_trunc, r0_trunc};
        end
    end
endmodule
