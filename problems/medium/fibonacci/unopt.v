// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input signed [7:0] in_0,
    output reg signed [15:0] out
);
    integer i;
    reg signed [15:0] a, b, temp;

    always @(*) begin
        a = 0;
        b = 1;
        out = 0;

        if (in_0 <= 0)
            out = 0;
        else if (in_0 == 1)
            out = 1;
        else begin
            for (i = 2; i <= 127; i = i + 1) begin
                if (in_0 >= i) begin
                    temp = a + b;
                    a = b;
                    b = temp;
                end
                if (in_0 == i)
                    out = b;
            end
        end
    end
endmodule
