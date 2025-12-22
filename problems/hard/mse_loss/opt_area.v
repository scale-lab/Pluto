// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input wire clk,                
    input wire rst_n,              
    input wire enable,            
    input signed [3:0] in_0_0, input signed [3:0] in_0_1, input signed [3:0] in_0_2, input signed [3:0] in_0_3, 
    input signed [3:0] in_1_0, input signed [3:0] in_1_1, input signed [3:0] in_1_2, input signed [3:0] in_1_3, 
    output reg signed [31:0] out); 

    wire signed [3:0] d0 = in_0_0 - in_1_0;
    wire signed [3:0] d1 = in_0_1 - in_1_1;
    wire signed [3:0] d2 = in_0_2 - in_1_2;
    wire signed [3:0] d3 = in_0_3 - in_1_3;
    wire signed [7:0] result;

    
    wire signed [7:0] sq0 = d0[3] ? ((-d0) * (-d0)) : (d0 * d0);
    wire signed [7:0] sq1 = d1[3] ? ((-d1) * (-d1)) : (d1 * d1);
    wire signed [7:0] sq2 = d2[3] ? ((-d2) * (-d2)) : (d2 * d2);
    wire signed [7:0] sq3 = d3[3] ? ((-d3) * (-d3)) : (d3 * d3);
    
    wire signed [9:0] sum = sq0 + sq1 + sq2 + sq3;
    
    assign result = sum >>> 2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out <= 32'b0;
        end else if (enable) begin
            out <= {{24{result[7]}}, result};  
        end
    end

endmodule