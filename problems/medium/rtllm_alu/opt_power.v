// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns/1ps
module opt_model (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [5:0]  aluc,
    output wire [31:0] r,
    output wire        zero,
    output wire        carry,
    output wire        negative,
    output wire        overflow,
    output wire        flag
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

    wire sub_mode   = (aluc==SUB) | (aluc==SUBU) | (aluc==SLT) | (aluc==SLTU);
    wire [31:0] b_eff = sub_mode ? ~b : b;
    wire        cin   = sub_mode;
    wire [32:0] sum33 = {1'b0,a} + {1'b0,b_eff} + cin;

    wire [31:0] add_res   = sum33[31:0];
    wire        add_carry = sum33[32];

    wire ovf = (a[31]^add_res[31]) & (b_eff[31]^add_res[31]);

    wire signed_lt  = add_res[31] ^ ovf;
    wire uns_lt     = ~add_carry;
    wire [31:0] slt_res  = {31'b0, signed_lt};
    wire [31:0] sltu_res = {31'b0, uns_lt};

    wire [31:0] and_res = a & b;
    wire [31:0] or_res  = a | b;
    wire [31:0] xor_res = a ^ b;
    wire [31:0] nor_res = ~(a | b);

    wire [4:0] sa5    = a[4:0];
    wire       any_hi = |a[31:5];

    wire [31:0] sll_full = any_hi ? 32'b0       : (b <<  sa5);
    wire [31:0] srl_full = any_hi ? 32'b0       : (b >>  sa5);
    wire [31:0] sra_full = any_hi ? {32{b[31]}} : ($signed(b) >>> sa5);

    wire [31:0] sllv_res = (b <<  a[4:0]);
    wire [31:0] srlv_res = (b >>  a[4:0]);
    wire [31:0] srav_res = ($signed(b) >>> a[4:0]);

    wire [31:0] lui_res = {a[15:0], 16'h0000};

    reg [31:0] r_int;
    always @* begin : result_mux
        (* parallel_case, full_case *)
        case (aluc)
            ADD, ADDU:  r_int = add_res;
            SUB, SUBU:  r_int = add_res;
            AND:        r_int = and_res;
            OR:         r_int = or_res;
            XOR:        r_int = xor_res;
            NOR:        r_int = nor_res;
            SLT:        r_int = slt_res;
            SLTU:       r_int = sltu_res;
            SLL:        r_int = sll_full;
            SRL:        r_int = srl_full;
            SRA:        r_int = sra_full;
            SLLV:       r_int = sllv_res;
            SRLV:       r_int = srlv_res;
            SRAV:       r_int = srav_res;
            LUI:        r_int = lui_res;
            JR:         r_int = 32'bz;         
            default:    r_int = 32'bz;       
        endcase
    end

    assign r    = r_int;
    assign zero = ~(|r_int);                 

    assign carry    = 1'bz;
    assign overflow = 1'bz;
    assign negative = 1'bz;
    assign flag     = (aluc==SLT)  ? signed_lt :
                      (aluc==SLTU) ? uns_lt    :
                                     1'bz;
endmodule
