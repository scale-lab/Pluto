// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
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
   
            wire p = a[i] ^ b[i];           
            assign sum[i] = p ^ carry[i];       
            assign carry[i+1] = a[i] & b[i] |   
                              p & carry[i];   
        end
    endgenerate
    
    assign cout = carry[DATA_WIDTH];
    
endmodule