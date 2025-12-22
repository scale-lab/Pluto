// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input clk,
    input rst,
    input [7:0] x,
    output reg [15:0] out
);

    reg [7:0] x_reg0, x_reg1, x_reg2, x_reg3;

    reg [15:0] sum1_stage1;
    reg [15:0] sum2_stage1;

    reg [15:0] sum_stage2;

    always @(posedge clk) begin
        if (rst) begin
            x_reg0 <= 8'b0;
            x_reg1 <= 8'b0;
            x_reg2 <= 8'b0;
            x_reg3 <= 8'b0;
            sum1_stage1 <= 16'b0;
            sum2_stage1 <= 16'b0;
            sum_stage2  <= 16'b0;
            out         <= 16'b0;
        end else begin
            x_reg0 <= x;
            x_reg1 <= x_reg0;
            x_reg2 <= x_reg1;
            x_reg3 <= x_reg2;

            sum1_stage1 <= x_reg0 + x_reg1;
            sum2_stage1 <= x_reg2 + x_reg3;

            sum_stage2 <= sum1_stage1 + sum2_stage1;

            out <= sum_stage2;
        end
    end

endmodule
