// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns/1ns

module opt_model (
    input  wire IN,
    input  wire CLK,
    input  wire RST,     
    output wire MATCH
);
    localparam [2:0] s0=3'b000, s1=3'b001, s2=3'b010,
                     s3=3'b011, s4=3'b100, s5=3'b101;

    reg [2:0] ST_cr, ST_nt;

    always @(posedge CLK or posedge RST) begin
        if (RST)
            ST_cr <= s0;
        else
            ST_cr <= ST_nt;
    end

    always @* begin
        ST_nt = s0;
        casez ({ST_cr, IN})
            {s0,1'b0}: ST_nt = s0;
            {s0,1'b1}: ST_nt = s1;

            {s1,1'b0}: ST_nt = s2;
            {s1,1'b1}: ST_nt = s1;

            {s2,1'b0}: ST_nt = s3;
            {s2,1'b1}: ST_nt = s1;

            {s3,1'b0}: ST_nt = s0;
            {s3,1'b1}: ST_nt = s4;

            {s4,1'b0}: ST_nt = s2;
            {s4,1'b1}: ST_nt = s5;

            {s5,1'b0}: ST_nt = s2;
            {s5,1'b1}: ST_nt = s1;

            default:   ST_nt = s0; 
        endcase
    end

    assign MATCH = (ST_cr == s4) & IN;

endmodule
