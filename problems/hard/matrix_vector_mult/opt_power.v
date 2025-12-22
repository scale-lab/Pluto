// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter DATA_WIDTH = 4                     
)(
    input  wire                           clk,
    input  wire                           rst,    

    input  wire signed [16*DATA_WIDTH-1:0] matrix_flat,
    input  wire signed [4*DATA_WIDTH-1:0]  vector_flat, 
    output reg  signed [4*2*DATA_WIDTH-1:0] result_flat 
);
    wire signed [DATA_WIDTH-1:0] matrix_elem [0:3][0:3];
    wire signed [DATA_WIDTH-1:0] vector_elem [0:3];
    
    genvar r, c, k;
    generate
        for (r = 0; r < 4; r = r+1) begin : MATRIX_ROW
            for (c = 0; c < 4; c = c+1) begin : MATRIX_COL
                assign matrix_elem[r][c] = matrix_flat[(r*4+c)*DATA_WIDTH +: DATA_WIDTH];
            end
        end
        
        for (k = 0; k < 4; k = k+1) begin : VECTOR_ELEM
            assign vector_elem[k] = vector_flat[k*DATA_WIDTH +: DATA_WIDTH];
        end
    endgenerate

    localparam PROD_W = 2*DATA_WIDTH;    
    localparam SUM_W  = PROD_W + 3;  

    wire signed [PROD_W-1:0] p[0:3][0:3];
    genvar i, j;
    generate
        for (i = 0; i < 4; i = i+1)
            for (j = 0; j < 4; j = j+1)
                assign p[i][j] = matrix_elem[i][j] * vector_elem[j];
    endgenerate

    wire signed [SUM_W-1:0] row_sum [0:3];
    generate
        for (i = 0; i < 4; i = i+1) begin : SUM_ROW
            wire signed [PROD_W+1:0] s0 = p[i][0] + p[i][1]; 
            wire signed [PROD_W+1:0] s1 = p[i][2] + p[i][3];
            assign row_sum[i] = s0 + s1;                
        end
    endgenerate
    
    wire signed [4*2*DATA_WIDTH-1:0] result_concat =
        { row_sum[3][2*DATA_WIDTH-1:0],
          row_sum[2][2*DATA_WIDTH-1:0],
          row_sum[1][2*DATA_WIDTH-1:0],
          row_sum[0][2*DATA_WIDTH-1:0] };
    
    wire signed [DATA_WIDTH-1:0] debug_m00 = matrix_elem[0][0];
    wire signed [DATA_WIDTH-1:0] debug_v0  = vector_elem[0];
    wire signed [PROD_W-1:0] debug_p00 = debug_m00 * debug_v0;

    always @(posedge clk) begin
        if (rst) begin
            result_flat <= '0;
        end
        else begin
            result_flat <= result_concat;
        end
    end

endmodule