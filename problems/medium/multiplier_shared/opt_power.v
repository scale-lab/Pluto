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
    reg [15:0] mult_a, mult_b;
    wire [31:0] mult_out;
    
    assign mult_out = mult_a * mult_b;
    
    always @(*) begin
        case (operation)
            2'b00: begin mult_a = in1; mult_b = in2; end
            2'b01: begin mult_a = in3; mult_b = in4; end
            2'b10: begin mult_a = in1; mult_b = in3; end
            2'b11: begin mult_a = in2; mult_b = in4; end
        endcase
    end
    
    always @(posedge clk) begin
        if (rst)
            result <= 0;
        else
            result <= mult_out;
    end
endmodule