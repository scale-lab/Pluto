// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model #(
    parameter DATA_WIDTH = 16
)(
    input clk,
    input rst,
    input [DATA_WIDTH-1:0] in1, in2, in3, in4,
    input [1:0] operation,
    output reg [2*DATA_WIDTH-1:0] result
);
    wire [2*DATA_WIDTH-1:0] mult_1_1, mult_1_2, mult_1_3, mult_1_4;
    wire [2*DATA_WIDTH-1:0] mult_2_1, mult_2_2, mult_2_3, mult_2_4;
    wire [2*DATA_WIDTH-1:0] mult_3_1, mult_3_2, mult_3_3, mult_3_4;
    wire [2*DATA_WIDTH-1:0] mult_4_1, mult_4_2, mult_4_3, mult_4_4;
    
    assign mult_1_1 = in1 * in1;
    assign mult_1_2 = in1 * in2;
    assign mult_1_3 = in1 * in3;
    assign mult_1_4 = in1 * in4;
    
    assign mult_2_1 = in2 * in1;
    assign mult_2_2 = in2 * in2;
    assign mult_2_3 = in2 * in3;
    assign mult_2_4 = in2 * in4;
    
    assign mult_3_1 = in3 * in1;
    assign mult_3_2 = in3 * in2;
    assign mult_3_3 = in3 * in3;
    assign mult_3_4 = in3 * in4;
    
    assign mult_4_1 = in4 * in1;
    assign mult_4_2 = in4 * in2;
    assign mult_4_3 = in4 * in3;
    assign mult_4_4 = in4 * in4;
    
    wire [2*DATA_WIDTH-1:0] result_00, result_01, result_10, result_11;
    
    assign result_00 = mult_1_2;  
    assign result_01 = mult_3_4; 
    assign result_10 = mult_1_3; 
    assign result_11 = mult_2_4;
    
    reg [2*DATA_WIDTH-1:0] selected_result;
    
    always @(*) begin
        case (operation[1])
            1'b0: begin
                case (operation[0])
                    1'b0: selected_result = result_00;
                    1'b1: selected_result = result_01;
                endcase
            end
            1'b1: begin
                case (operation[0])
                    1'b0: selected_result = result_10;
                    1'b1: selected_result = result_11;
                endcase
            end
        endcase
    end
    
    always @(posedge clk) begin
        if (rst) begin
            result <= {(2*DATA_WIDTH){1'b0}};
        end else begin
            result <= selected_result;
        end
    end
    
endmodule