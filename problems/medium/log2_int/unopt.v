// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input  signed [15:0] in_0,
    output signed [7:0]  out
);
    wire [15:0] abs_val = in_0[15] ? -in_0 : in_0; 
    reg  [7:0] result;

    always @(*) begin
        if (in_0 <= 0)
            result = 0;
        else if (abs_val[15]) result = 15;
        else if (abs_val[14]) result = 14;
        else if (abs_val[13]) result = 13;
        else if (abs_val[12]) result = 12;
        else if (abs_val[11]) result = 11;
        else if (abs_val[10]) result = 10;
        else if (abs_val[9])  result = 9;
        else if (abs_val[8])  result = 8;
        else if (abs_val[7])  result = 7;
        else if (abs_val[6])  result = 6;
        else if (abs_val[5])  result = 5;
        else if (abs_val[4])  result = 4;
        else if (abs_val[3])  result = 3;
        else if (abs_val[2])  result = 2;
        else if (abs_val[1])  result = 1;
        else                 result = 0;
    end

    assign out = result;
endmodule
