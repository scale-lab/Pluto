// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input clk,
    input reset,
    input signed [7:0] in_0,
    input signed [3:0] in_1,
    output signed [15:0] out,
    output reg valid_out 
);
    reg signed [15:0] result;
    integer i;

    always @(*) begin
        result = 16'sd1;

        if (in_1 < 0) begin
            result = 16'sd0; 
        end else begin
            for (i = 0; i < 8; i = i + 1) begin  
                if (i < in_1)
                    result = result * in_0;
            end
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