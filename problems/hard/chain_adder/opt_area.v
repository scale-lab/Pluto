
// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        in_valid,
    input  wire signed [16*8-1:0] x_flat,
    output reg         out_valid,
    output reg signed [31:0] y
);
    wire signed [15:0] x0 = x_flat[16*0 +: 16];
    wire signed [15:0] x1 = x_flat[16*1 +: 16];
    wire signed [15:0] x2 = x_flat[16*2 +: 16];
    wire signed [15:0] x3 = x_flat[16*3 +: 16];
    wire signed [15:0] x4 = x_flat[16*4 +: 16];
    wire signed [15:0] x5 = x_flat[16*5 +: 16];
    wire signed [15:0] x6 = x_flat[16*6 +: 16];
    wire signed [15:0] x7 = x_flat[16*7 +: 16];

    wire signed [19:0] s0 = {{4{x0[15]}}, x0};
    wire signed [19:0] s1 = {{4{x1[15]}}, x1};
    wire signed [19:0] s2 = {{4{x2[15]}}, x2};
    wire signed [19:0] s3 = {{4{x3[15]}}, x3};
    wire signed [19:0] s4 = {{4{x4[15]}}, x4};
    wire signed [19:0] s5 = {{4{x5[15]}}, x5};
    wire signed [19:0] s6 = {{4{x6[15]}}, x6};
    wire signed [19:0] s7 = {{4{x7[15]}}, x7};

    wire signed [19:0] m0 = s0;                              
    wire signed [19:0] m1 = s1 + (s1 <<< 1);                  
    wire signed [19:0] m2 = s2 + (s2 <<< 2);                 
    wire signed [19:0] m3 = s3 + (s3 <<< 1) + (s3 <<< 2);    
    wire signed [19:0] m4 = s4 + (s4 <<< 3);                 
    wire signed [19:0] m5 = s5 + (s5 <<< 1) + (s5 <<< 3);    
    wire signed [19:0] m6 = s6 + (s6 <<< 2) + (s6 <<< 3);    
    wire signed [19:0] m7 = s7 + (s7 <<< 1) + (s7 <<< 2) + (s7 <<< 3); 

    wire signed [22:0] sum_small =
        $signed({{3{m0[19]}}, m0}) +
        $signed({{3{m1[19]}}, m1}) +
        $signed({{3{m2[19]}}, m2}) +
        $signed({{3{m3[19]}}, m3}) +
        $signed({{3{m4[19]}}, m4}) +
        $signed({{3{m5[19]}}, m5}) +
        $signed({{3{m6[19]}}, m6}) +
        $signed({{3{m7[19]}}, m7});

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out_valid <= 1'b0;
            y         <= '0;
        end else begin
            out_valid <= in_valid;
            if (in_valid) begin
                y <= {{(32-23){sum_small[22]}}, sum_small};
            end
        end
    end
endmodule

