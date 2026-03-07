// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  logic signed [15:0] in_0,
    output logic signed [ 7:0] out
);

    logic [15:0] x;
    logic [ 7:0] root;
    logic [10:0] rem;
    logic [10:0] trial;

    always_comb begin
        x     = in_0[15] ? 16'd0 : in_0[15:0];
        root  = 8'd0;
        rem   = 11'd0;
        trial = 11'd0;

        for (int i = 0; i < 8; i++) begin
            rem  = {rem[8:0], x[15:14]};
            x    = {x[13:0], 2'b00};
            root = root << 1;

            trial = {2'b00, root, 1'b1};

            if (rem >= trial) begin
                rem     = rem - trial;
                root[0] = 1'b1;
            end
        end

        out = $signed(root);
    end

endmodule