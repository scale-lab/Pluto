// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter
  DATA_WIDTH = 8
) (
  input clk,
  input resetn,
  output logic [DATA_WIDTH-1:0] out
);
    logic [DATA_WIDTH-1:0] count; 

    always_ff @(posedge clk) begin
        if (!resetn) begin
            count <= 0;
        end else begin
            count <= count + 1;
        end
    end

    assign out = count ^ (count >> 1);

endmodule