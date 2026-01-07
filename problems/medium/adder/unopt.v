// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module full_adder (
    input logic a,    
    input logic b,    
    input logic cin,  
    output logic sum,
    output logic cout 
);
    assign sum = a ^ b ^ cin;
    assign cout = (a & b) | (cin & (a | b));
endmodule

module unopt_model #(
    parameter DATA_WIDTH = 32  
) (
    input [DATA_WIDTH-1:0] a,     
    input [DATA_WIDTH-1:0] b,   
    output [DATA_WIDTH-1:0] sum, 
    output cout                  
);
    wire [DATA_WIDTH:0] carry;
    
    assign carry[0] = 1'b0;
    
    genvar i;
    generate
        for (i = 0; i < DATA_WIDTH; i = i + 1) begin : adder_bits
            full_adder fa (
                .a(a[i]),
                .b(b[i]),
                .cin(carry[i]),
                .sum(sum[i]),
                .cout(carry[i+1])
            );
        end
    endgenerate
    
    assign cout = carry[DATA_WIDTH];
    
endmodule