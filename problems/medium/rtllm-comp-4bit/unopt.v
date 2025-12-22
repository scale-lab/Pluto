// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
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