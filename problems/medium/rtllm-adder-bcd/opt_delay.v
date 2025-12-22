// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire       Cin,
    output wire [3:0] Sum,   
    output wire       Cout 
);

    wire [3:0] s;
    wire       c4;
    assign {c4, s} = A + B + Cin;


    wire K = c4 | (s[3] & (s[2] | s[1]));

    wire       sum0   = s[0];

    wire       sum1   = s[1] ^ K;
    wire       c1_fix = s[1] & K;

    wire       add2   = K ^ c1_fix;
    wire       sum2   = s[2] ^ add2;
    wire       c2_fix = (s[2] & add2) | (K & c1_fix);

    wire       sum3   = s[3] ^ c2_fix;

    assign Sum[0] = sum0;              
    assign Sum[1] = K ? sum1 : s[1];
    assign Sum[2] = K ? sum2 : s[2];
    assign Sum[3] = K ? sum3 : s[3];

    assign Cout  = K;
endmodule