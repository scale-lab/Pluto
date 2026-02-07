// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input signed [15:0] in_0,
    output signed [7:0] out
);
    reg [15:0] x;
    reg [7:0] result;
    reg [7:0] trial;
    integer i;

    assign out = result;

    always @(*) begin
        if (in_0 < 0) begin
            result = 0;
        end else begin
            x = in_0;
            result = 0;

            for (i = 7; i >= 0; i = i - 1) begin
                trial = result | (1 << i);
                if (trial * trial <= x)
                    result = trial;
            end
        end
    end
endmodule
