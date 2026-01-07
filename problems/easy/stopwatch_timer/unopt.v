// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model #(parameter
  DATA_WIDTH = 16,
  MAX = 99
) (
    input clk,
    input reset, start, stop,
    output logic [DATA_WIDTH-1:0] count
);
    logic state;
    logic [DATA_WIDTH-1:0] temp;
    logic [DATA_WIDTH-1:0] next_temp;
    logic next_state;

    always@(posedge clk) begin
        if (reset) begin
            next_temp <= 0;
            next_state <= 0;
        end else if (stop) begin
            next_state <= 0;
        end else if (start || state) begin
            next_state <= 1;
            if (temp == MAX) begin
                next_temp <= 0;
            end else begin
                next_temp <= temp + 1;
            end
        end
    end

    always @(*) begin
        temp <= next_temp;
        state <= next_state;
    end

    assign count = temp;
    
endmodule