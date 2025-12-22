// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input [7:0] din,
    input clk,
    input resetn,
    output reg [17:0] dout,
    output reg run
);

    reg [2:0] cnt;
    reg [7:0] mem [5:0];
    reg [15:0] a1b1, a2b2, a3b3;

    always @(posedge clk) begin
        if (!resetn || cnt == 5) begin
            cnt <= 0;
        end else begin
            cnt <= cnt + 1;
        end
    end

    always @(posedge clk) begin
        if (!resetn) begin
            mem[0] <= 0;
            mem[1] <= 0;
            mem[2] <= 0;
            mem[3] <= 0;
            mem[4] <= 0;
            mem[5] <= 0;
        end else begin
            mem[cnt] <= din;
        end
    end

    always @(*) begin
        if (cnt == 0) begin
            a1b1 = mem[0] * mem[3];
            a2b2 = mem[1] * mem[4];
            a3b3 = mem[2] * mem[5];
            dout = a1b1 + a2b2 + a3b3;
            run = 1;
        end else begin
            run = 0;
        end
    end

    
endmodule