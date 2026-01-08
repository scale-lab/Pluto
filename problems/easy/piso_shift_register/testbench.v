// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns / 1ps

module stimulus_gen #(
    parameter DATA_WIDTH = 32
)(
    input clk,
    input resetn,
    output reg [DATA_WIDTH-1:0] din,
    output reg din_en
);
    initial begin
        din = 0;
        din_en = 0;
    end

    always @(posedge clk) begin
        if (!resetn) begin
            din <= 0;
            din_en <= 0;
        end
        else begin
            din <= $random;
            din_en <= $random;
        end
    end
endmodule

module tb();
    parameter DATA_WIDTH = 32;
    
    reg clk = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;
    
    wire [DATA_WIDTH-1:0] din;
    wire din_en;
    
    wire dout_opt, dout_unopt;
    
    integer errors = 0;
    integer clocks = 0;
    integer total_cycles = 200;
    
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, din, din_en, dout_opt, dout_unopt);
    end
    
    wire tb_match = (dout_opt === dout_unopt);
    
    stimulus_gen #(.DATA_WIDTH(DATA_WIDTH)) stim (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .din_en(din_en)
    );
    
    opt_model #(.DATA_WIDTH(DATA_WIDTH)) opt_model_inst (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .din_en(din_en),
        .dout(dout_opt)
    );
    
    unopt_model #(.DATA_WIDTH(DATA_WIDTH)) unopt_model_inst (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .din_en(din_en),
        .dout(dout_unopt)
    );
    
    initial begin
        resetn = 0;
        #20 resetn = 1;
    end
    
    always @(posedge clk) begin
        clocks = clocks + 1;
        
        if (!tb_match) begin
            $display("Mismatch detected at cycle %0d: dout_opt=%b, dout_unopt=%b", clocks, dout_opt, dout_unopt);
            errors = errors + 1;
        end
        
        if (clocks >= total_cycles) begin
            $finish;
        end
    end
    
    initial begin
        #1000000;
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule