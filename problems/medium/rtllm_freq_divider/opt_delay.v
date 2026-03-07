// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (CLK_in,CLK_50,CLK_10,CLK_1,RST);
input CLK_in,RST;
output reg CLK_50,CLK_10,CLK_1;

localparam [2:0] RELOAD_10  = 3'd4;
localparam [5:0] RELOAD_100 = 6'd49;

reg [2:0] cnt_10;
reg [5:0] cnt_100;

wire term_10  = ~|cnt_10;
wire term_100 = ~|cnt_100;

always @(posedge CLK_in or posedge RST) begin
	if (RST) begin
		CLK_50<= 1'b0;
    end else begin
		CLK_50<= ~CLK_50;
    end
end

always @(posedge CLK_in or posedge RST) begin
	if (RST) begin
		CLK_10<= 1'b0;
        cnt_10<=RELOAD_10;
    end else if (term_10) begin
		CLK_10<= ~CLK_10;
        cnt_10<=RELOAD_10;
    end else begin
        cnt_10<=cnt_10-1'b1;
    end
end

always @(posedge CLK_in or posedge RST) begin
	if (RST) begin
		CLK_1<= 1'b0;
        cnt_100<=RELOAD_100;
    end else if (term_100) begin
		CLK_1<= ~CLK_1;
        cnt_100<=RELOAD_100;
    end else begin
        cnt_100<=cnt_100-1'b1;
    end
end

endmodule
