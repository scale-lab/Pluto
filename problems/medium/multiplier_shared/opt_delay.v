// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model(
    input clk, rst,
    input [15:0] in1, in2, in3, in4,
    input [1:0] operation,
    output reg [31:0] result
);
    wire [31:0] mult_result1, mult_result2, mult_result3, mult_result4;
    
    assign mult_result1 = in1 * in2; 
    assign mult_result2 = in3 * in4; 
    assign mult_result3 = in1 * in3;  
    assign mult_result4 = in2 * in4; 
    
    always @(posedge clk) begin
        if (rst)
            result <= 0;
        else begin
            case (operation[1])
                1'b0: begin
                    case (operation[0])
                        1'b0: result <= mult_result1;  
                        1'b1: result <= mult_result2;  
                    endcase
                end
                1'b1: begin
                    case (operation[0])
                        1'b0: result <= mult_result3; 
                        1'b1: result <= mult_result4; 
                    endcase
                end
            endcase
        end
    end
endmodule