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
    output wire sequence_detected
);
    reg [1:0] st;
    wire st1 = st[1];
    wire st0 = st[0];
    wire n1  = (~data_in) & (st1 ^ st0);
    wire n0  = data_in | (st1 & (~st0));

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) st <= 2'b00;
        else        st <= {n1, n0};
    end

    assign sequence_detected = st1 & st0 & data_in;
endmodule
