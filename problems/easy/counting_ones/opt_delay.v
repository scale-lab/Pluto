// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter DATA_WIDTH = 16
) (
    input  logic [DATA_WIDTH-1:0] din,
    output logic [$clog2(DATA_WIDTH):0] dout
);
    logic [15:0] x;

    always_comb begin
        x = din;
        x = x - ((x >> 1) & 16'h5555);
        x = (x & 16'h3333) + ((x >> 2) & 16'h3333);
        x = (x + (x >> 4)) & 16'h0F0F;
        dout = x[3:0] + x[11:8];
    end

endmodule