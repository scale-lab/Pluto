// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input wire clk,              
    input wire rst_n,  
    input wire enable,    
    input signed [3:0] in_0_0, input signed [3:0] in_0_1, input signed [3:0] in_0_2, input signed [3:0] in_0_3, 
    input signed [3:0] in_1_0, input signed [3:0] in_1_1, input signed [3:0] in_1_2, input signed [3:0] in_1_3, 
    output reg signed [31:0] out); 

    wire signed [3:0] diff0, diff1, diff2, diff3;
    wire signed [7:0] sq0, sq1, sq2, sq3;
    
    assign diff0 = in_0_0 - in_1_0;
    assign diff1 = in_0_1 - in_1_1;
    assign diff2 = in_0_2 - in_1_2;
    assign diff3 = in_0_3 - in_1_3;
    
    assign sq0 = diff0 * diff0;
    assign sq1 = diff1 * diff1;
    assign sq2 = diff2 * diff2;
    assign sq3 = diff3 * diff3;
    
    wire signed [9:0] sum = sq0 + sq1 + sq2 + sq3;
    wire signed [7:0] result = sum >>> 2;  

    
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out <= 0;
        end else if (enable) begin
            out <= {{24{result[7]}}, result}; 
        end
    end
    
endmodule