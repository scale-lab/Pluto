// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.

module opt_model(
    clk,
    rst_n,
    clk_div
);
    input  clk;
    input  rst_n;
    output clk_div;

    parameter integer NUM_DIV = 5;
    localparam integer CNTW = (NUM_DIV <= 2) ? 2 : $clog2(NUM_DIV);
    localparam [CNTW-1:0] DIV_M1 = NUM_DIV - 1;
    localparam [CNTW-1:0] HALF_D = NUM_DIV / 2;

    reg [CNTW-1:0] cnt1;
    reg [CNTW-1:0] cnt2;
    reg            clk_div1, clk_div2;

    always @(posedge clk or negedge rst_n)
        if(!rst_n)
            cnt1 <= 0;
        else if(cnt1 < DIV_M1)
            cnt1 <= cnt1 + 1'b1;
        else
            cnt1 <= 0;

    always @(posedge clk or negedge rst_n)
        if(!rst_n)
            clk_div1 <= 1'b1;
        else if(cnt1 < HALF_D)
            clk_div1 <= 1'b1;
        else
            clk_div1 <= 1'b0;

    always @(negedge clk or negedge rst_n)
        if(!rst_n)
        cnt2 <= 0;
        else if(cnt2 < DIV_M1)
        cnt2 <= cnt2 + 1'b1;
        else
        cnt2 <= 0;

    always @(negedge clk or negedge rst_n)
        if(!rst_n)
            clk_div2 <= 1'b1;
        else if(cnt2 < HALF_D)
            clk_div2 <= 1'b1;
        else
            clk_div2 <= 1'b0;

    assign clk_div = clk_div1 | clk_div2;
        
endmodule
