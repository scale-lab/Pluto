// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns / 1ps

module opt_model(
    input  [31:0] a,
    input  [31:0] b,
    input  [5:0]  aluc,
    output [31:0] r,
    output        zero,
    output        carry,
    output        negative,
    output        overflow,
    output        flag
);
    localparam ADD  = 6'b100000,
               ADDU = 6'b100001,
               SUB  = 6'b100010,
               SUBU = 6'b100011,
               AND  = 6'b100100,
               OR   = 6'b100101,
               XOR  = 6'b100110,
               NOR  = 6'b100111,
               SLT  = 6'b101010,
               SLTU = 6'b101011,
               SLL  = 6'b000000,
               SRL  = 6'b000010,
               SRA  = 6'b000011,
               SLLV = 6'b000100,
               SRLV = 6'b000110,
               SRAV = 6'b000111,
               JR   = 6'b001000,
               LUI  = 6'b001111;

    wire signed [31:0] a_signed = a;
    wire signed [31:0] b_signed = b;

    wire [31:0] add_u  = a + b;
    wire [31:0] sub_u  = a - b;
    wire signed [31:0] add_s = a_signed + b_signed;
    wire signed [31:0] sub_s = a_signed - b_signed;

    wire [31:0] and_res = a & b;
    wire [31:0] or_res  = a | b;
    wire [31:0] xor_res = a ^ b;
    wire [31:0] nor_res = ~(a | b);

    wire slt_res  = (a_signed < b_signed);
    wire sltu_res = (a < b);

    wire [4:0] shamt5 = a[4:0];

    wire [31:0] sll_full  = (b <<  a);             
    wire [31:0] srl_full  = (b >>  a);            
    wire [31:0] sra_full  = ($signed(b) >>> a_signed);
    wire [31:0] sllv_res  = (b <<  shamt5);
    wire [31:0] srlv_res  = (b >>  shamt5);
    wire [31:0] srav_res  = ($signed(b) >>> shamt5);

    wire [31:0] lui_res = {a[15:0], 16'h0000};

    wire sel_ADD  = (aluc==ADD);
    wire sel_ADDU = (aluc==ADDU);
    wire sel_SUB  = (aluc==SUB);
    wire sel_SUBU = (aluc==SUBU);
    wire sel_AND  = (aluc==AND);
    wire sel_OR   = (aluc==OR);
    wire sel_XOR  = (aluc==XOR);
    wire sel_NOR  = (aluc==NOR);
    wire sel_SLT  = (aluc==SLT);
    wire sel_SLTU = (aluc==SLTU);
    wire sel_SLL  = (aluc==SLL);
    wire sel_SRL  = (aluc==SRL);
    wire sel_SRA  = (aluc==SRA);
    wire sel_SLLV = (aluc==SLLV);
    wire sel_SRLV = (aluc==SRLV);
    wire sel_SRAV = (aluc==SRAV);
    wire sel_LUI  = (aluc==LUI);
    wire sel_JR   = (aluc==JR);

    wire any_sel = sel_ADD|sel_ADDU|sel_SUB|sel_SUBU|sel_AND|sel_OR|sel_XOR|sel_NOR|
                   sel_SLT|sel_SLTU|sel_SLL|sel_SRL|sel_SRA|sel_SLLV|sel_SRLV|sel_SRAV|sel_LUI;

    wire [31:0] r_known =
          (sel_ADD  ? add_s  : 32'b0) |
          (sel_ADDU ? add_u  : 32'b0) |
          (sel_SUB  ? sub_s  : 32'b0) |
          (sel_SUBU ? sub_u  : 32'b0) |
          (sel_AND  ? and_res: 32'b0) |
          (sel_OR   ? or_res : 32'b0) |
          (sel_XOR  ? xor_res: 32'b0) |
          (sel_NOR  ? nor_res: 32'b0) |
          (sel_SLT  ? {31'b0, slt_res } : 32'b0) |
          (sel_SLTU ? {31'b0, sltu_res} : 32'b0) |
          (sel_SLL  ? sll_full : 32'b0) |
          (sel_SRL  ? srl_full : 32'b0) |
          (sel_SRA  ? sra_full : 32'b0) |
          (sel_SLLV ? sllv_res : 32'b0) |
          (sel_SRLV ? srlv_res : 32'b0) |
          (sel_SRAV ? srav_res : 32'b0) |
          (sel_LUI  ? lui_res  : 32'b0);

    assign r = (any_sel && !sel_JR) ? r_known : 32'bz;


    assign zero = (r == 32'b0) ? 1'b1 : 1'b0;

    assign flag = (sel_SLT)  ? slt_res  :
                  (sel_SLTU) ? sltu_res :
                               1'bz;

    assign carry    = 1'bz;
    assign negative = 1'bz;
    assign overflow = 1'bz;
endmodule
