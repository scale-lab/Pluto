// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  wire [15:0] a,
    input  wire [15:0] b,
    input  wire        Cin,
    output wire [15:0] y,
    output wire        Co
);

    localparam N = 16;

    wire [N-1:0] P0 = a ^ b;  
    wire [N-1:0] G0 = a & b;   

    wire [N-1:0] P1, G1;
    wire [N-1:0] P2, G2;
    wire [N-1:0] P3, G3;
    wire [N-1:0] P4, G4;

    genvar i;

    generate
        for (i = 0; i < N; i = i + 1) begin : lvl1
            assign P1[i] = (i >= 1) ? (P0[i] & P0[i-1]) : P0[i];
            assign G1[i] = (i >= 1) ? (G0[i] | (P0[i] & G0[i-1])) : G0[i];
        end
    endgenerate

    generate
        for (i = 0; i < N; i = i + 1) begin : lvl2
            assign P2[i] = (i >= 2) ? (P1[i] & P1[i-2]) : P1[i];
            assign G2[i] = (i >= 2) ? (G1[i] | (P1[i] & G1[i-2])) : G1[i];
        end
    endgenerate

    generate
        for (i = 0; i < N; i = i + 1) begin : lvl3
            assign P3[i] = (i >= 4) ? (P2[i] & P2[i-4]) : P2[i];
            assign G3[i] = (i >= 4) ? (G2[i] | (P2[i] & G2[i-4])) : G2[i];
        end
    endgenerate

    generate
        for (i = 0; i < N; i = i + 1) begin : lvl4
            assign P4[i] = (i >= 8) ? (P3[i] & P3[i-8]) : P3[i];
            assign G4[i] = (i >= 8) ? (G3[i] | (P3[i] & G3[i-8])) : G3[i];
        end
    endgenerate


    wire [N:0] C;
    assign C[0] = Cin;

    generate
        for (i = 1; i <= N; i = i + 1) begin : carries
            assign C[i] = G4[i-1] | (P4[i-1] & Cin);
        end
    endgenerate

    assign y  = P0 ^ C[15:0];
    assign Co = G4[15] | (P4[15] & Cin);

endmodule
