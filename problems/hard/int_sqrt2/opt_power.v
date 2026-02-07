// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input signed [15:0] in_0,
    output reg signed [7:0] out
);
    reg [15:0] x;
    reg [15:0] rem;
    reg [7:0] res;
    integer i;

    always @(*) begin
        if (in_0 < 0) begin
            out = 0;
        end else begin
            x = in_0;
            rem = 0;
            res = 0;

            for (i = 0; i < 8; i = i + 1) begin
                rem = (rem << 2) | (x[15:14]); 
                x = x << 2;
                res = res << 1;
                if (rem >= ((res << 1) | 1)) begin
                    rem = rem - ((res << 1) | 1);
                    res = res | 1;
                end
            end

            out = res;
        end
    end
endmodule
