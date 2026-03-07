// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  logic        s,
    input  logic [31:0] A,
    input  logic [31:0] B,
    input  logic [31:0] C,
    input  logic [31:0] D,
    output logic [32:0] Z
);
   logic [31:0] sum_ab, sum_cd;
   logic        carry_ab, carry_cd;

   kogge_stone_32 u_add_ab (
    .a   (A),
    .b   (B),
    .cin (1'b0),
    .sum (sum_ab),
    .cout(carry_ab)
   );

   kogge_stone_32 u_add_cd (
    .a   (C),
    .b   (D),
    .cin (1'b0),
    .sum (sum_cd),
    .cout(carry_cd)
   );

   assign Z = s ? {carry_ab, sum_ab} : {carry_cd, sum_cd};

endmodule


module kogge_stone_32 (
    input  logic [31:0] a,
    input  logic [31:0] b,
    input  logic        cin,
    output logic [31:0] sum,
    output logic        cout
);

    logic [31:0] g_init, p_init;
    logic [31:0] g_l1, p_l1;
    logic [31:0] g_l2, p_l2;
    logic [31:0] g_l3, p_l3;
    logic [31:0] g_l4;
    logic [32:0] carry;

    assign g_init = a & b;
    assign p_init = a ^ b;

    assign g_l1 = g_init | (p_init & {g_init[30:0], cin});
    assign p_l1 = p_init & {p_init[30:0], 1'b1};

    assign g_l2 = g_l1 | (p_l1 & {g_l1[29:0], 2'b00});
    assign p_l2 = p_l1 & {p_l1[29:0], 2'b11};

    assign g_l3 = g_l2 | (p_l2 & {g_l2[27:0], 4'b0000});
    assign p_l3 = p_l2 & {p_l2[27:0], 4'b1111};

    assign g_l4 = g_l3 | (p_l3 & {g_l3[23:0], 8'b00000000});

    assign carry[0]    = cin;
    assign carry[31:1] = g_l4[30:0];
    assign carry[32]   = g_l4[31];

    assign sum  = p_init ^ carry[31:0];
    assign cout = carry[32];

endmodule
