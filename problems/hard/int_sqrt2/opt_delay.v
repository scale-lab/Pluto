// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input signed [15:0] in_0,
    output signed [7:0] out
);
    integer i;
    reg [15:0] x;
    reg [15:0] rem;
    reg [7:0] root;
    reg [15:0] rem_next;
    reg [7:0] root_next;
    reg [15:0] trial;

    always @(*) begin
        x = (in_0 < 0) ? 0 : in_0;
        rem = 0;
        root = 0;

        for (i = 0; i < 8; i = i + 1) begin
            root_next = root << 1;
            rem_next = (rem << 2) | x[15:14];
            x = x << 2;
            trial = (root_next << 1) | 1;

            if (rem_next >= trial) begin
                rem_next = rem_next - trial;
                root_next = root_next | 1;
            end

            rem = rem_next;
            root = root_next;
        end
    end

    assign out = root;

endmodule

