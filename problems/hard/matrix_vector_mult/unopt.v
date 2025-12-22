// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model #(
    parameter int DATA_WIDTH = 4
)(
    input  wire                                clk,
    input  wire                                rst,   
    input  wire signed [16*DATA_WIDTH-1:0]     matrix_flat,
    input  wire signed [ 4*DATA_WIDTH-1:0]     vector_flat,
    output reg  signed [4*2*DATA_WIDTH-1:0]    result_flat
);
    localparam int PROD_W = 2*DATA_WIDTH;
    localparam int ROW_W  = PROD_W + 2;  

    wire signed [DATA_WIDTH-1:0] m [0:15];
    wire signed [DATA_WIDTH-1:0] v [0:3];
    genvar gi;
    generate
        for (gi = 0; gi < 16; gi = gi + 1)
            assign m[gi] = matrix_flat[gi*DATA_WIDTH +: DATA_WIDTH];
        for (gi = 0; gi < 4; gi = gi + 1)
            assign v[gi] = vector_flat[gi*DATA_WIDTH +: DATA_WIDTH];
    endgenerate

    wire signed [ROW_W-1:0] r0 = m[ 0]*v[0] + m[ 1]*v[1] + m[ 2]*v[2] + m[ 3]*v[3];
    wire signed [ROW_W-1:0] r1 = m[ 4]*v[0] + m[ 5]*v[1] + m[ 6]*v[2] + m[ 7]*v[3];
    wire signed [ROW_W-1:0] r2 = m[ 8]*v[0] + m[ 9]*v[1] + m[10]*v[2] + m[11]*v[3];
    wire signed [ROW_W-1:0] r3 = m[12]*v[0] + m[13]*v[1] + m[14]*v[2] + m[15]*v[3];

   
    wire signed [2*DATA_WIDTH-1:0] r0_trunc = r0[2*DATA_WIDTH-1:0];
    wire signed [2*DATA_WIDTH-1:0] r1_trunc = r1[2*DATA_WIDTH-1:0];
    wire signed [2*DATA_WIDTH-1:0] r2_trunc = r2[2*DATA_WIDTH-1:0];
    wire signed [2*DATA_WIDTH-1:0] r3_trunc = r3[2*DATA_WIDTH-1:0];

    wire signed [4*2*DATA_WIDTH-1:0] result_concat  = {r3_trunc, r2_trunc, r1_trunc, r0_trunc};


    always @(posedge clk) begin
        if (rst) result_flat <= '0;
        else     result_flat <= result_concat ;
    end
endmodule
