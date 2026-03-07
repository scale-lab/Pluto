// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model(
    input  [32:1] A,
    input  [32:1] B,
    output [32:1] S,
    output        C32
);
    wire px1,gx1,px2,gx2;
    wire c16;

    CLA_16_fast CLA1(
        .A (A[16:1]),
        .B (B[16:1]),
        .c0(1'b0),
        .S (S[16:1]),
        .px(px1),
        .gx(gx1)
    );

    CLA_16_fast CLA2(
        .A (A[32:17]),
        .B (B[32:17]),
        .c0(c16),
        .S (S[32:17]),
        .px(px2),
        .gx(gx2)
    );

    assign c16 = gx1 | (px1 & 1'b0);
    assign C32 = gx2 | (px2 & c16);
endmodule

module CLA_16_fast(
    input  [16:1] A,
    input  [16:1] B,
    input         c0,
    output [16:1] S,
    output        px, gx
);
    wire c4,c8,c12;
    wire Pm1,Gm1,Pm2,Gm2,Pm3,Gm3,Pm4,Gm4;

    adder_4_fast adder1(.x(A[4:1]),   .y(B[4:1]),   .c0(c0),  .c4(), .F(S[4:1]),   .Gm(Gm1), .Pm(Pm1));
    adder_4_fast adder2(.x(A[8:5]),   .y(B[8:5]),   .c0(c4),  .c4(), .F(S[8:5]),   .Gm(Gm2), .Pm(Pm2));
    adder_4_fast adder3(.x(A[12:9]),  .y(B[12:9]),  .c0(c8),  .c4(), .F(S[12:9]),  .Gm(Gm3), .Pm(Pm3));
    adder_4_fast adder4(.x(A[16:13]), .y(B[16:13]), .c0(c12), .c4(), .F(S[16:13]), .Gm(Gm4), .Pm(Pm4));

    assign c4  = Gm1 | (Pm1 & c0);
    assign c8  = Gm2 | (Pm2 & Gm1) | (Pm2 & Pm1 & c0);
    assign c12 = Gm3 | (Pm3 & Gm2) | (Pm3 & Pm2 & Gm1) | (Pm3 & Pm2 & Pm1 & c0);

    assign px = Pm1 & Pm2 & Pm3 & Pm4;
    assign gx = Gm4 | (Pm4 & Gm3) | (Pm4 & Pm3 & Gm2) | (Pm4 & Pm3 & Pm2 & Gm1);
endmodule

module adder_4_fast(
    input  [4:1] x,
    input  [4:1] y,
    input        c0,
    output       c4,
    output [4:1] F,
    output       Gm,
    output       Pm
);
    wire [4:1] p = x ^ y;
    wire [4:1] g = x & y;

    wire c1 = g[1] | (p[1] & c0);
    wire c2 = g[2] | (p[2] & g[1]) | (p[2] & p[1] & c0);
    wire c3 = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & c0);
    assign c4 = g[4] | (p[4] & g[3]) | (p[4] & p[3] & g[2]) | (p[4] & p[3] & p[2] & g[1]) | (p[4] & p[3] & p[2] & p[1] & c0);

    assign F[1] = p[1] ^ c0;
    assign F[2] = p[2] ^ c1;
    assign F[3] = p[3] ^ c2;
    assign F[4] = p[4] ^ c3;

    assign Pm = &p;
    assign Gm = g[4] | (p[4] & g[3]) | (p[4] & p[3] & g[2]) | (p[4] & p[3] & p[2] & g[1]);
endmodule
