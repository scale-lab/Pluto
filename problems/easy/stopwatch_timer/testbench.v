// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input clk,
    input reset,
    output reg start,
    output reg stop
);
    initial begin
        repeat(200) @(posedge clk) begin
            start = $random;
            stop = $random;
        end
    end
endmodule

module tb();
    reg clk = 0;
    reg reset = 0;
    initial forever #5 clk = ~clk;
    initial begin
        #10 reset = 1;
        #10 reset = 0;
    end

    wire [15:0] count_opt, count_unopt;
    wire start, stop;
    
    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, reset, count_opt, count_unopt);
    end

    wire tb_match;
    assign tb_match = (count_opt === count_unopt);

    stimulus_gen stim (
        .clk(clk),
        .reset(reset),
        .start(start),
        .stop(stop)
    );

    opt_model #(.DATA_WIDTH(16), .MAX(99)) opt_model (
        .clk(clk),
        .reset(reset),
        .start(start),
        .stop(stop),
        .count(count_opt)
    );

    unopt_model #(.DATA_WIDTH(16), .MAX(99)) unopt_model (
        .clk(clk),
        .reset(reset),
        .start(start),
        .stop(stop),
        .count(count_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;
        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | reset=%b | start=%b | stop=%b | count_opt=%0d | count_unopt=%0d | match=%b",
            $time, clocks, reset, start, stop, count_opt, count_unopt, tb_match);

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %1d out of %1d samples", errors, clocks);
            $display("Simulation finished at %0d ps", $time);
            $finish;
        end
    end

    initial begin
        #1000000
        $display("TIMEOUT");
        $finish();
    end
endmodule
