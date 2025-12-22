// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model #(
    parameter W = 8  
)(
    input  wire                     clk,
    input  wire                     rstn,     
    input  wire                     in_valid,
    input  wire signed [W*9-1:0]    image, 
    input  wire signed [W*4-1:0]    kernel,  
    output reg                      out_valid,
    output reg signed [16*4-1:0]    result 
);

    integer i, j, ki, kj, out_idx;
    reg signed [15:0] sum;

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            out_valid <= 1'b0;
            result    <= {16*4{1'b0}};
        end else begin
            out_valid <= in_valid;
            if (in_valid) begin
                out_idx = 0;
                for (i = 0; i < 2; i = i + 1) begin
                    for (j = 0; j < 2; j = j + 1) begin
                        sum = 0;
                        for (ki = 0; ki < 2; ki = ki + 1) begin
                            for (kj = 0; kj < 2; kj = kj + 1) begin
                                sum = sum + 
                                      $signed(image[((i+ki)*3 + (j+kj))*W +: W]) *
                                      $signed(kernel[(ki*2 + kj)*W +: W]);
                            end
                        end
                        result[out_idx*16 +: 16] <= sum;
                        out_idx = out_idx + 1;
                    end
                end
            end
        end
    end

endmodule
