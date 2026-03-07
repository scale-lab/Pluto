// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter int DATA_WIDTH = 32
) (
    input  wire                   clk,
    input  wire                   resetn,
    output  [DATA_WIDTH-1:0]      out,
    output logic                  valid
);

    logic [DATA_WIDTH-1:0] fib_prev;
    logic [DATA_WIDTH-1:0] fib_current;

    always_ff @(posedge clk) begin
        if (!resetn) begin
            fib_prev    <= 0;
            fib_current <= 'd1;
            valid       <= 1'b0;
        end else begin
            fib_prev    <= fib_current;
            fib_current <= fib_prev + fib_current;

            // Output becomes valid once we start producing real sequence values
            valid <= 1'b1;
        end
    end

  assign out = fib_current; 

endmodule