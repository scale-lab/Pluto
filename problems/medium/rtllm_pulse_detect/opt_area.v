// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns/1ns

module opt_model(    
    input clk,
    input rst_n,
    input data_in,
    output data_out
);
reg h1, h2;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        h1 <= 1'b0;
        h2 <= 1'b0;
    end else begin
        h2 <= h1;
        h1 <= data_in;
    end
end

assign data_out = rst_n & (~data_in) & h1 & (~h2);

endmodule