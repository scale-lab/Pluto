// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model #(
    parameter int DATA_WIDTH = 32
) (
    input  wire                   clk,
    input  wire                   resetn,   
    output logic [DATA_WIDTH-1:0] out       
);
    logic [DATA_WIDTH-1:0] a;

    wire [DATA_WIDTH-1:0] next;

    assign next = a + out;

    always_ff @(posedge clk) begin
        if (!resetn) begin
            a   <= '0;                                       
            out <= {{(DATA_WIDTH-1){1'b0}}, 1'b1};            
        end else begin
            a   <= out;
            out <= next;                                 
        end
    end
endmodule
