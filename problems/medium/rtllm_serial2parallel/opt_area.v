// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns/1ns
module opt_model (
    input  wire       clk,
    input  wire       rst_n,         
    input  wire       din_serial,
    input  wire       din_valid,
    output reg  [7:0] dout_parallel,
    output reg        dout_valid
);
 
    reg [7:0] din_tmp;

    reg [2:0] cnt;

    wire tc = &cnt;

    wire [7:0] din_next = {din_tmp[6:0], din_serial};

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt <= 3'b000;
        end else if (din_valid) begin
            cnt <= tc ? 3'b000 : (cnt + 3'b001);
        end else begin
            cnt <= 3'b000; 
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            din_tmp <= 8'b0;
        end else if (din_valid) begin
            din_tmp <= din_next;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            dout_parallel <= 8'b0;
            dout_valid    <= 1'b0;
        end else begin
            dout_valid <= 1'b0;          
            if (din_valid && tc) begin
                dout_parallel <= din_next;   
                dout_valid    <= 1'b1;     
            end
        end
    end
endmodule
