// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter
  DATA_WIDTH = 16,
  MAX = 99
) (
    input clk,
    input reset, start, stop,
    output logic [DATA_WIDTH-1:0] count
);
    logic state;

    always_ff @(posedge clk) begin
        if (reset) begin
            count <= 0;
            state <= 0;
        end else if (stop) begin
            state <= 0;
        end else if (start || state) begin
            state <= 1;
            count <= (count == MAX) ? 0 : count + 1;
        end
    end

endmodule