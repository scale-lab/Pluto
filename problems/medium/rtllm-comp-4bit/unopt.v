// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// Portions derived from RTLLM, Copyright (c) 2024 Nora Lu
//
// This file contains code under multiple licenses:
// - BSD-style license (see LICENSE file)
// - MIT License for RTLLM-derived portions (see LICENSE file)
module unopt_model(
    input [3:0] A,   
    input [3:0] B,   
    output A_greater, 
    output A_equal,   
    output A_less     
);

    wire [3:0] diff;  
    wire cout;       

    assign {cout, diff} = A - B;

    assign A_greater = (~cout && diff != 4'b0000);

    assign A_equal = (A == B);

    assign A_less = cout;

endmodule