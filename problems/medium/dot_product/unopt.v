// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input  wire [7:0]  din,
    input  wire        clk,
    input  wire        resetn,  
    output reg  [17:0] dout,
    output reg         run
);
    reg [2:0] cnt;
    reg [7:0] mem [0:5];
    integer i;

    always @(posedge clk) begin
        if (!resetn) begin
            cnt <= 3'd0;
            for (i = 0; i < 6; i = i + 1)
                mem[i] <= 8'd0;
            dout <= 18'd0;
            run  <= 1'b1;         
        end else begin
            run <= 1'b0;

            mem[cnt] <= din;

            if (cnt == 3'd5) begin
                dout <= (mem[0] * mem[3]) +
                        (mem[1] * mem[4]) +
                        (mem[2] * din);
                run  <= 1'b1;
                cnt  <= 3'd0;
            end else begin
                cnt <= cnt + 3'd1;
            end
        end
    end
endmodule
