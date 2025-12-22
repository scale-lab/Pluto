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
    localparam [1:0] S0=2'b00, S1=2'b01, S2=2'b10, S3=2'b11;

    reg [1:0] st, st_n;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) st <= S0;
        else        st <= st_n;
    end

    always @* begin
        case ({st, data_in})
            {S0,1'b0}: st_n = S0;
            {S0,1'b1}: st_n = S1;

            {S1,1'b0}: st_n = S2;
            {S1,1'b1}: st_n = S1;

            {S2,1'b0}: st_n = S3;
            {S2,1'b1}: st_n = S1;

            {S3,1'b0}: st_n = S0;
            {S3,1'b1}: st_n = S1; 
            default:   st_n = S0;
        endcase
    end

    assign sequence_detected = (st == S3) & data_in;
endmodule
