// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  [3:0] in_0,  
    input  [3:0] in_1,  
    input  [3:0] in_2,  
    output reg [3:0] out
);
    integer i;
    reg [3:0] mod, exp;
    reg [3:0] base;      
    reg [3:0] result;    
    reg [7:0] prod;    

    always @(*) begin
        mod = in_2;

        if (mod == 4'd0) begin
            out = 4'd0;
        end else begin
            exp = in_1;

            if (exp == 4'd0) begin
                out = (mod == 4'd1) ? 4'd0 : 4'd1;
            end else begin
                base   = in_0 % mod;
                result = (mod == 4'd1) ? 4'd0 : 4'd1;

                for (i = 0; i < 4; i = i + 1) begin
                    if (exp[0]) begin
                        prod   = result * base;
                        result = prod % mod;
                    end
                    prod = base * base;
                    base = prod % mod;

                    exp = exp >> 1;
                end
                out = result; 
            end
        end
    end
endmodule
