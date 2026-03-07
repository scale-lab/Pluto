// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter integer DATA_WIDTH = 16
) (
    input  logic [DATA_WIDTH-1:0] din,
    output logic [$clog2(DATA_WIDTH+1)-1:0] dout
);
    integer idx;
    logic [$clog2(DATA_WIDTH+1)-1:0] count;
    always_comb begin
        count = '0;
        for (idx = 0; idx < DATA_WIDTH; idx = idx + 1) begin
            count = count + din[idx];
        end
        dout = count;
    end

endmodule