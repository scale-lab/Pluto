// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module fast_adder_9 (
    input  wire [8:0] A,
    input  wire [8:0] B,
    input  wire       Cin,
    output wire [8:0] Sum,
    output wire       Cout
);
    wire [8:0] P = A ^ B;
    wire [8:0] G = A & B;
    
    wire [8:0] C;
    
    assign C[0] = Cin;
    assign C[1] = G[0] | (P[0] & Cin);
    assign C[2] = G[1] | (P[1] & G[0]) | (P[1] & P[0] & Cin);
    
    wire g10 = G[1] | (P[1] & G[0]);
    wire p10 = P[1] & P[0];
    wire g32 = G[3] | (P[3] & G[2]);
    wire p32 = P[3] & P[2];
    wire g30 = g32 | (p32 & g10);
    wire p30 = p32 & p10;
    
    assign C[3] = G[2] | (P[2] & g10) | (P[2] & p10 & Cin);
    assign C[4] = g30 | (p30 & Cin);
    
    wire g54 = G[5] | (P[5] & G[4]);
    wire p54 = P[5] & P[4];
    wire g50 = g54 | (p54 & g30);
    wire p50 = p54 & p30;
    
    assign C[5] = G[4] | (P[4] & g30) | (P[4] & p30 & Cin);
    assign C[6] = g50 | (p50 & Cin);
    
    wire g76 = G[7] | (P[7] & G[6]);
    wire p76 = P[7] & P[6];
    wire g70 = g76 | (p76 & g50);
    wire p70 = p76 & p50;
    
    assign C[7] = G[6] | (P[6] & g50) | (P[6] & p50 & Cin);
    assign C[8] = g70 | (p70 & Cin);
    
    assign Sum = P ^ C;
    assign Cout = G[8] | (P[8] & g70) | (P[8] & p70 & Cin);
endmodule

module div_stage_opt (
    input  wire [7:0] rem_in,
    input  wire       bit_in,
    input  wire [7:0] B,
    output wire [7:0] rem_out,
    output wire       qbit
);
    wire [8:0] trial = {rem_in, bit_in};
    
    wire [8:0] diff;
    wire borrow_out;
    
    fast_adder_9 sub_unit (
        .A(trial),
        .B(~{1'b0, B}),
        .Cin(1'b1),
        .Sum(diff),
        .Cout(borrow_out)
    );
    
    assign qbit = borrow_out;
    assign rem_out = borrow_out ? diff[7:0] : trial[7:0];
endmodule

module opt_model (
    input  wire [15:0] A,
    input  wire [7:0]  B,
    output wire [15:0] result,
    output wire [15:0] odd
);
    wire div0 = ~(|B);

    wire [7:0] rem[0:16];
    wire [15:0] q_bits;
    
    assign rem[0] = 8'b0;
    
    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : DIVS
            wire [7:0] local_rem_out;
            wire local_qbit;
            
            div_stage_opt stage (
                .rem_in(rem[i]),
                .bit_in(A[15-i]),
                .B(B),
                .rem_out(local_rem_out),
                .qbit(local_qbit)
            );
            
            assign rem[i+1] = local_rem_out;
            assign q_bits[15-i] = local_qbit;
        end
    endgenerate
    
    assign result = div0 ? 16'hFFFF : q_bits;
    assign odd = div0 ? {16'h0000} : {8'b0, rem[16]};
endmodule