// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter integer MUL2_DIV_CLK = 7   
) (
    input  wire clk,
    input  wire rst_n,     
    output wire clk_div   
);
    localparam integer CNTW = (MUL2_DIV_CLK <= 2) ? 2 : $clog2(MUL2_DIV_CLK);
    reg [CNTW-1:0] cnt;

    localparam integer HALF_F = MUL2_DIV_CLK/2;     
    localparam integer POS2   = HALF_F + 1;       

    wire eq_0   = ~|cnt;
    wire eq_1   = (cnt == {{(CNTW-1){1'b0}}, 1'b1});
    wire eq_pos = (cnt == POS2[CNTW-1:0]);      

    reg clk_ave_r;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt       <= {CNTW{1'b0}};
            clk_ave_r <= 1'b0;
        end else begin
            if (cnt == MUL2_DIV_CLK[CNTW-1:0] - 1) cnt <= {CNTW{1'b0}}; else cnt <= cnt + 1'b1;

            clk_ave_r <= (eq_0 | eq_pos);
        end
    end

    reg clk_adjust_r;
    always @(negedge clk or negedge rst_n) begin
        if (!rst_n) begin
            clk_adjust_r <= 1'b0;
        end else begin
            clk_adjust_r <= (eq_1 | eq_pos);
        end
    end
    assign clk_div = clk_adjust_r | clk_ave_r;
endmodule
