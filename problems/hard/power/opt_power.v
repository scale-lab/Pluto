// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input clk,
    input reset,
    input signed [7:0] in_0,
    input signed [3:0] in_1,
    output signed [15:0] out,
    output reg valid_out  
);
    reg signed [15:0] result;
    wire signed [3:0] exp = in_1;
    wire signed [15:0] base = {{8{in_0[7]}}, in_0}; 
    
    always @(*) begin
        if (exp < 0) begin
            result = 16'sd0;
        end else if (exp == 0) begin
            result = 16'sd1;
        end else if (exp == 1) begin
            result = base;
        end else if (exp == 2) begin
            result = base * base;
        end else if (exp == 3) begin
            result = base * base * base;
        end else if (exp == 4) begin
            result = base * base * base * base;
        end else if (exp == 5) begin
            result = base * base * base * base * base;
        end else if (exp == 6) begin
            result = base * base * base * base * base * base;
        end else if (exp == 7) begin
            result = base * base * base * base * base * base * base;
        end else begin
            result = 16'sd1;
            if (exp[0]) result = result * base;
            if (exp[1]) result = result * (base * base);
            if (exp[2]) result = result * ((base * base) * (base * base));
            if (exp[3]) result = result * (((base * base) * (base * base)) * ((base * base) * (base * base)));
        end
    end
    
    assign out = result;
    
    always @(posedge clk) begin
        if (reset) begin
            valid_out <= 1'b0;
        end else begin
            valid_out <= 1'b1;
        end
    end
endmodule