// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns/1ps
module opt_model(
    input wire clk,
    input wire rst,
    input wire [7:0] dividend,    
    input wire [7:0] divisor,    
    input wire sign,       

    input wire opn_valid,   
    output reg res_valid,   
    input wire res_ready,   
    output wire [15:0] result
);

    reg [15:0] SR;
    reg [8:0] NEG_DIV; 
    reg [2:0] state_info; 
    reg [2:0] cnt;
    
    wire running = state_info[0];
    wire dividend_neg = state_info[1];
    wire quotient_neg = state_info[2];
    
    wire CO;
    wire [8:0] sub_result;
    assign {CO, sub_result} = {1'b0, SR[15:8]} + NEG_DIV;
    
    wire start = ~running & opn_valid & ~res_valid;
    wire last = (cnt == 3'd7);
    
    always @(posedge clk) begin
        if(rst) begin
            SR <= 0;
            NEG_DIV <= 0;
            state_info <= 0;
            cnt <= 0;
        end
        else if(start) begin
            cnt <= 0;
            state_info <= {
                sign & (dividend[7] ^ divisor[7]), 
                sign & dividend[7],              
                1'b1                         
            };
            
            NEG_DIV <= (sign & divisor[7]) ? 
                       {1'b1, divisor} : 
                       (~{1'b0, divisor} + 1'b1);
            
            SR <= {7'b0, 
                   (sign & dividend[7]) ? (~dividend + 1'b1) : dividend, 
                   1'b0};
        end
        else if(running) begin
            if(last) begin
                state_info[0] <= 0;
                cnt <= 0;
                SR[15:8] <= CO ? sub_result[7:0] : SR[15:8];
                SR[0] <= CO;
            end
            else begin
                cnt <= cnt + 1;
                SR <= {CO ? sub_result[6:0] : SR[14:8], 
                       SR[7:1], CO, 1'b0};
            end
        end
    end
    
    wire [7:0] REMAINER = SR[15:8];
    wire [7:0] QUOTIENT = SR[7:0];
    
    assign result = {
        dividend_neg ? (~REMAINER + 1'b1) : REMAINER,
        quotient_neg ? (~QUOTIENT + 1'b1) : QUOTIENT
    };
    
    always @(posedge clk) begin
        res_valid <= rst ? 0 : 
                     (running & last) ? 1 :
                     (res_valid & res_ready) ? 0 : res_valid;
    end

endmodule