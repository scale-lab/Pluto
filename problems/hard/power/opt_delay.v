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
    output reg signed [15:0] out,
    output reg valid_out
);

    reg signed [15:0] base_s1;
    reg signed [15:0] base_squared_s1;
    reg signed [3:0] exp_s1;
    reg valid_s1;
    
    reg signed [15:0] partial_result_s2;
    reg signed [15:0] base_squared_s2;
    reg signed [3:0] exp_s2;
    reg valid_s2;
    
    reg signed [15:0] result_s3;
    reg valid_s3;
    
    always @(posedge clk) begin
        if (reset) begin
            base_s1 <= 16'sd0;
            base_squared_s1 <= 16'sd0;
            exp_s1 <= 4'sd0;
            valid_s1 <= 1'b0;
        end else begin
            base_s1 <= {{8{in_0[7]}}, in_0};
            base_squared_s1 <= {{8{in_0[7]}}, in_0} * {{8{in_0[7]}}, in_0};
            exp_s1 <= in_1;
            valid_s1 <= 1'b1;
        end
    end
    
    always @(posedge clk) begin
        if (reset) begin
            partial_result_s2 <= 16'sd0;
            base_squared_s2 <= 16'sd0;
            exp_s2 <= 4'sd0;
            valid_s2 <= 1'b0;
        end else begin
            if (exp_s1 < 0) begin
                partial_result_s2 <= 16'sd0;
            end else if (exp_s1 == 0) begin
                partial_result_s2 <= 16'sd1;
            end else if (exp_s1 == 1) begin
                partial_result_s2 <= base_s1;
            end else if (exp_s1 == 2) begin
                partial_result_s2 <= base_squared_s1;
            end else begin
                reg signed [15:0] temp;
                temp = 16'sd1;
                if (exp_s1[0]) temp = temp * base_s1;
                if (exp_s1[1]) temp = temp * base_squared_s1;
                partial_result_s2 <= temp;
            end
            
            base_squared_s2 <= base_squared_s1;
            exp_s2 <= exp_s1;
            valid_s2 <= valid_s1;
        end
    end
    
    always @(posedge clk) begin
        if (reset) begin
            result_s3 <= 16'sd0;
            valid_s3 <= 1'b0;
        end else begin
            if (exp_s2 <= 2) begin
                result_s3 <= partial_result_s2;
            end else begin
                reg signed [15:0] temp;
                reg signed [15:0] base_pow4;
                reg signed [15:0] base_pow8;
                
                base_pow4 = base_squared_s2 * base_squared_s2;
                base_pow8 = base_pow4 * base_pow4;
                
                temp = partial_result_s2;
                if (exp_s2[2]) temp = temp * base_pow4;
                if (exp_s2[3]) temp = temp * base_pow8;
                
                result_s3 <= temp;
            end
            valid_s3 <= valid_s2;
        end
    end
    
    always @(posedge clk) begin
        if (reset) begin
            out <= 16'sd0;
            valid_out <= 1'b0;
        end else begin
            out <= result_s3;
            valid_out <= valid_s3;
        end
    end

endmodule