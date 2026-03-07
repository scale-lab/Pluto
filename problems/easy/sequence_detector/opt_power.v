// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  logic clk,
    input  logic resetn,
    input  logic din,
    output logic dout
);

    logic s1, s0;
    logic n1, n0;

    always_comb begin
        n1 = (s0 & ~din) | (s1 & ~s0 & din);
        n0 = din;
        dout = s1 & s0 & ~din;
    end

    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            s1 <= 1'b0;
            s0 <= 1'b0;
        end else begin
            s1 <= n1;
            s0 <= n0;
        end
    end

endmodule