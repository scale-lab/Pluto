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
    reg [3:0] m, b, one_m;
    reg [3:0] a1, a2, a4, a8;   
    reg [3:0] p0, p1, p2, p3;  
    reg [3:0] t0, t1, res;    
    reg [7:0] mul;              

    always @* begin
        m = in_2;

        if (m == 4'd0) begin
            out = 4'd0;
        end else begin
            b = in_1;

            one_m = (m == 4'd1) ? 4'd0 : 4'd1;

            if (b == 4'd0) begin
                out = one_m;
            end else begin
                a1  = in_0 % m;       
                mul = a1 * a1; a2 = mul % m;   
                mul = a2 * a2; a4 = mul % m;   
                mul = a4 * a4; a8 = mul % m;   

                p0 = b[0] ? a1 : one_m;  
                p1 = b[1] ? a2 : one_m;  
                p2 = b[2] ? a4 : one_m;  
                p3 = b[3] ? a8 : one_m;  

                mul = p0 * p1;  t0  = mul % m;
                mul = p2 * p3;  t1  = mul % m;
                mul = t0 * t1;  res = mul % m;

                out = res;
            end
        end
    end
endmodule
