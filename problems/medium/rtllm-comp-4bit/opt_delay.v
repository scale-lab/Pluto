// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  [3:0] A,
    input  [3:0] B,
    output       A_greater,
    output       A_equal,
    output       A_less
);

    wire [3:0] x = A ^ B;     
    wire [3:0] g = A & ~B;   
    wire [3:0] l = ~A & B;  

    wire n3 = ~x[3], n2 = ~x[2], n1 = ~x[1], n0 = ~x[0];

    wire eq_hi = n3 & n2;
    wire eq_lo = n1 & n0;
    assign A_equal = eq_hi & eq_lo;

    wire p2 = n3;
    wire p1 = eq_hi;      
    wire p0 = eq_hi & n1;  

    wire win3 = g[3];     
    wire win2 = g[2] & p2;
    wire win1 = g[1] & p1;
    wire win0 = g[0] & p0;

    wire lose3 = l[3];
    wire lose2 = l[2] & p2;
    wire lose1 = l[1] & p1;
    wire lose0 = l[0] & p0;

    assign A_greater = (win3 | win2) | (win1 | win0);
    assign A_less    = (lose3 | lose2) | (lose1 | lose0);
endmodule
