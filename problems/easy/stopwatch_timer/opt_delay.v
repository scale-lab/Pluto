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
    logic [DATA_WIDTH-1:0] temp;
    
    logic [DATA_WIDTH-1:0] temp_plus_one;
    logic at_max;
    logic counting_condition;
    
    always_comb begin
        temp_plus_one = temp + 1;
        at_max = (temp == MAX);
        counting_condition = (start || state) && !stop;
    end
    
    always_ff @(posedge clk) begin
        if (reset) begin
            temp <= 0;
            state <= 0;
        end else if (stop) begin
            state <= 0;
        end else if (start || state) begin
            state <= 1;
            temp <= at_max ? 0 : temp_plus_one;
        end
    end

    assign count = temp;

endmodule