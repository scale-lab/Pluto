// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns / 1ps

module tb();
    parameter DATA_WIDTH = 32;
    
    reg clk = 0;
    reg resetn = 0;
    reg [DATA_WIDTH-1:0] din;
    reg din_en;
    
    wire dout_opt, dout_unopt;
    
    integer errors = 0;
    integer clocks = 0;
    integer total_cycles = 200;
    
    initial forever #5 clk = ~clk; 
    
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, din, din_en, dout_opt, dout_unopt);
    end
    
    initial begin
        #10 resetn = 1;
    end
    
    initial begin
        repeat(total_cycles) begin
            @(posedge clk);
            din <= $random;
            din_en <= $random;
        end
    end
    
    opt_model #(DATA_WIDTH) opt_model_inst (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .din_en(din_en),
        .dout(dout_opt)
    );
    
    unopt_model #(DATA_WIDTH) unopt_model_inst (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .din_en(din_en),
        .dout(dout_unopt)
    );
    
    always @(posedge clk) begin
        clocks = clocks + 1;
        if (dout_opt !== dout_unopt) begin
            $display("Mismatch detected at cycle %0d: dout_opt=%b, dout_unopt=%b", clocks, dout_opt, dout_unopt);
            errors = errors + 1;
        end
        
        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %1d out of %1d samples", errors, clocks);
            $display("Simulation finished at %0d ps", $time);
            $finish;
        end
    end
    
    initial begin
        #1000000;
        $display("TIMEOUT");
        $finish();
    end
endmodule