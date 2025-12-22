// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input  [3:0] in_0,  
    input  [3:0] in_1,  
    input  [3:0] in_2,  
    output [3:0] out
);
    reg  [3:0] result;
    wire [3:0] mod = in_2;

    wire is_mod_zero = (mod == 4'd0);

    reg  [3:0] base1, sq1, sq2, sq3; 
    reg  [3:0] p0, p1, p2, p3;       
    reg  [3:0] t0, t1;               
    reg  [3:0] one_mod;       

    reg  [7:0] mul;         

    always @(*) begin
        if (is_mod_zero) begin
            result = 4'd0;
        end else begin
            one_mod = (mod == 4'd1) ? 4'd0 : 4'd1;

            base1 = in_0 % mod;

            mul  = base1 * base1;
            sq1  = mul % mod;

            mul  = sq1 * sq1;
            sq2  = mul % mod;

            mul  = sq2 * sq2;
            sq3  = mul % mod;

            p0 = in_1[0] ? base1 : one_mod; 
            p1 = in_1[1] ? sq1   : one_mod; 
            p2 = in_1[2] ? sq2   : one_mod; 
            p3 = in_1[3] ? sq3   : one_mod; 

            mul = p0 * p1;  t0 = mul % mod;
            mul = p2 * p3;  t1 = mul % mod;

            mul = t0 * t1;  result = mul % mod;
        end
    end

    assign out = result;
endmodule
