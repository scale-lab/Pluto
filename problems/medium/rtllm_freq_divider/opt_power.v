// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (CLK_in, CLK_50, CLK_10, CLK_1, RST);
input CLK_in, RST;
output reg CLK_50, CLK_10, CLK_1;

reg [2:0] cnt_5;
reg [3:0] cnt_10x;

always @(posedge CLK_in or posedge RST) begin
    if (RST) begin
        CLK_50  <= 1'b0;
        CLK_10  <= 1'b0;
        CLK_1   <= 1'b0;
        cnt_5   <= 3'd4;
        cnt_10x <= 4'd9;
    end else begin
        CLK_50 <= ~CLK_50;

        if (cnt_5 == 3'd0) begin
            cnt_5  <= 3'd4;
            CLK_10 <= ~CLK_10;

            // Update /100 stage only on /10 boundary to cut switching.
            if (cnt_10x == 4'd0) begin
                cnt_10x <= 4'd9;
                CLK_1   <= ~CLK_1;
            end else begin
                cnt_10x <= cnt_10x - 1'b1;
            end
        end else begin
            cnt_5 <= cnt_5 - 1'b1;
        end
    end
end

endmodule
