// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter
  DATA_WIDTH=32
) (
  input clk,
  input resetn,
  output logic [DATA_WIDTH-1:0] out
);

    logic [DATA_WIDTH-1:0] fib_prev;
    logic [DATA_WIDTH-1:0] fib_current;

    always @(posedge clk) begin
        if (!resetn) begin
            fib_prev <= 1;
            fib_current <= 1;
            out <= 1; 
        end else begin
            logic [DATA_WIDTH-1:0] next_fib;
            next_fib = fib_prev + fib_current;

            fib_prev <= fib_current;
            fib_current <= next_fib;
            out <= fib_current;
        end
    end

endmodule