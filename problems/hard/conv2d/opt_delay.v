// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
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

    wire signed [W-1:0] img [0:8];
    wire signed [W-1:0] ker [0:3];

    assign img[0] = image[W*0 +: W];
    assign img[1] = image[W*1 +: W];
    assign img[2] = image[W*2 +: W];
    assign img[3] = image[W*3 +: W];
    assign img[4] = image[W*4 +: W];
    assign img[5] = image[W*5 +: W];
    assign img[6] = image[W*6 +: W];
    assign img[7] = image[W*7 +: W];
    assign img[8] = image[W*8 +: W];

    assign ker[0] = kernel[W*0 +: W];
    assign ker[1] = kernel[W*1 +: W];
    assign ker[2] = kernel[W*2 +: W];
    assign ker[3] = kernel[W*3 +: W];

    wire signed [15:0] p_w [0:15];

    assign p_w[0]  = $signed(img[0]) * $signed(ker[0]);
    assign p_w[1]  = $signed(img[1]) * $signed(ker[1]);
    assign p_w[2]  = $signed(img[3]) * $signed(ker[2]);
    assign p_w[3]  = $signed(img[4]) * $signed(ker[3]);

    assign p_w[4]  = $signed(img[1]) * $signed(ker[0]);
    assign p_w[5]  = $signed(img[2]) * $signed(ker[1]);
    assign p_w[6]  = $signed(img[4]) * $signed(ker[2]);
    assign p_w[7]  = $signed(img[5]) * $signed(ker[3]);

    assign p_w[8]  = $signed(img[3]) * $signed(ker[0]);
    assign p_w[9]  = $signed(img[4]) * $signed(ker[1]);
    assign p_w[10] = $signed(img[6]) * $signed(ker[2]);
    assign p_w[11] = $signed(img[7]) * $signed(ker[3]);

    assign p_w[12] = $signed(img[4]) * $signed(ker[0]);
    assign p_w[13] = $signed(img[5]) * $signed(ker[1]);
    assign p_w[14] = $signed(img[7]) * $signed(ker[2]);
    assign p_w[15] = $signed(img[8]) * $signed(ker[3]);

    reg v1, v2, v3;

    reg signed [15:0] p_r [0:15];

    reg signed [16:0] s1 [0:7];

    reg signed [17:0] s2 [0:3]; 

    integer i;

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            v1 <= 1'b0;
            for (i = 0; i < 16; i = i + 1) p_r[i] <= '0;
        end else begin
            v1 <= in_valid;
            if (in_valid) begin
                for (i = 0; i < 16; i = i + 1) p_r[i] <= p_w[i];
            end
        end
    end

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            v2 <= 1'b0;
            for (i = 0; i < 8; i = i + 1) s1[i] <= '0;
        end else begin
            v2 <= v1;
            if (v1) begin
                s1[0] <= $signed(p_r[0])  + $signed(p_r[1]);
                s1[1] <= $signed(p_r[2])  + $signed(p_r[3]);

                s1[2] <= $signed(p_r[4])  + $signed(p_r[5]);
                s1[3] <= $signed(p_r[6])  + $signed(p_r[7]);

                s1[4] <= $signed(p_r[8])  + $signed(p_r[9]);
                s1[5] <= $signed(p_r[10]) + $signed(p_r[11]);

                s1[6] <= $signed(p_r[12]) + $signed(p_r[13]);
                s1[7] <= $signed(p_r[14]) + $signed(p_r[15]);
            end
        end
    end

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            v3      <= 1'b0;
            out_valid <= 1'b0;
            s2[0]   <= '0; s2[1] <= '0; s2[2] <= '0; s2[3] <= '0;
            result  <= '0;
        end else begin
            v3 <= v2;

            if (v2) begin
                s2[0] <= $signed(s1[0]) + $signed(s1[1]); 
                s2[1] <= $signed(s1[2]) + $signed(s1[3]); 
                s2[2] <= $signed(s1[4]) + $signed(s1[5]); 
                s2[3] <= $signed(s1[6]) + $signed(s1[7]);
            end

            out_valid <= v3;
            if (v3) begin
                result[16*0 +: 16] <= s2[0][15:0];
                result[16*1 +: 16] <= s2[1][15:0];
                result[16*2 +: 16] <= s2[2][15:0];
                result[16*3 +: 16] <= s2[3][15:0];
            end
        end
    end

endmodule
