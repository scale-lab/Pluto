// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter integer NUM_DIV = 5 
) (
    input  wire clk,
    input  wire rst_n,    
    output reg  clk_div
);
    localparam integer HALF_A   = NUM_DIV/2;            
    localparam integer HALF_B   = NUM_DIV - HALF_A;     
    localparam integer MAX_HALF = (HALF_A > HALF_B) ? HALF_A : HALF_B;

    localparam integer CNTW = (MAX_HALF <= 1) ? 1 : $clog2(MAX_HALF);

    reg  [CNTW-1:0] cnt;  
    reg             sel; 
    wire            term = ~|cnt; 

    wire [CNTW-1:0] reload_val = sel ? (HALF_B-1) : (HALF_A-1);
   
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            clk_div <= 1'b0;
            sel     <= 1'b0;           
            cnt     <= (HALF_A-1);
        end else if (term) begin
            clk_div <= ~clk_div;      
            sel     <= ~sel;          
            cnt     <= reload_val; 
        end else begin
            cnt <= cnt - 1'b1;      
        end
    end
endmodule
