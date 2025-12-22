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
    output reg  MATCH
);
    reg [5:0] S, S_next;

    always @(posedge CLK or posedge RST) begin
        if (RST)
            S <= 6'b000001;         
        else
            S <= S_next;
    end

    wire in1 =  IN;
    wire in0 = ~IN;
    always @* begin
        S_next[0] = (S[0] & in0) | (S[3] & in0);                 
        S_next[1] = (S[0] & in1) | (S[1] & in1) | (S[2] & in1) 
                   | (S[5] & in1);                               
        S_next[2] = (S[1] & in0) | (S[4] & in0) | (S[5] & in0);  
        S_next[3] = (S[2] & in0);                               
        S_next[4] = (S[3] & in1);                                
        S_next[5] = (S[4] & in1);                            
    end

    always @(posedge CLK or posedge RST) begin
        if (RST)
            MATCH <= 1'b0;
        else
            MATCH <= S[5];
    end
endmodule
