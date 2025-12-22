// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns/1ns
module opt_model (
    input  wire clk,
    input  wire rst_n,    
    input  wire data_in,
    output reg  data_out   
);
    reg h1, h2;

    wire pulse_d = (~data_in) & h1 & (~h2);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            h1       <= 1'b0;
            h2       <= 1'b0;
            data_out <= 1'b0;
        end else begin
            data_out <= pulse_d;  
            h2       <= h1;    
            h1       <= data_in;
        end
    end
endmodule
