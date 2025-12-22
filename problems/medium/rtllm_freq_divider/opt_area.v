// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (CLK_in, CLK_50, CLK_10, CLK_1, RST);
input CLK_in, RST;
output reg CLK_50, CLK_10, CLK_1;

reg [3:0] cnt_10;
reg [6:0] cnt_100;

always @(posedge CLK_in or posedge RST) begin
    if (RST) begin
        CLK_50 <= 1'b0;
    end
    else begin
        CLK_50 <= ~CLK_50;
    end
end

always @(posedge CLK_in or posedge RST) begin
    if (RST) begin
        CLK_10 <= 1'b0;
        cnt_10 <= 4'd4;
    end
    else begin
        if (cnt_10 == 4'd0) begin
            cnt_10 <= 4'd4;
            CLK_10 <= ~CLK_10;
        end
        else begin
            cnt_10 <= cnt_10 - 1'b1;
        end
    end
end

always @(posedge CLK_in or posedge RST) begin
    if (RST) begin
        CLK_1 <= 1'b0;
        cnt_100 <= 7'd49;
    end
    else begin
        if (cnt_100 == 7'd0) begin
            cnt_100 <= 7'd49;
            CLK_1 <= ~CLK_1;
        end
        else begin
            cnt_100 <= cnt_100 - 1'b1;
        end
    end
end

endmodule