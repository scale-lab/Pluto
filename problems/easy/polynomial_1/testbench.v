// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps / 1 ps

module stimulus_gen (
    input clk,
    input resetn,
    output reg [7:0] in
);
    initial begin
        in = 0;
    end

    always @(posedge clk) begin
        if (!resetn)
            in <= 0;
        else 
            in <= $random;
    end
endmodule

module tb();

    reg clk = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;

    wire [7:0] in;
    wire signed [15:0] out_opt, out_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_inputs = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, in, out_opt, out_unopt);
    end

    wire tb_match = (out_opt === out_unopt);

    stimulus_gen stim (
        .clk(clk),
        .resetn(resetn),
        .in(in)
    );

    opt_model opt_model (
        .in_0(in),
        .out(out_opt)
    );

    unopt_model unopt_model (
        .in_0(in),
        .out(out_unopt)
    );

    initial begin
        resetn = 0;
        #20 resetn = 1;
    end

    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | x=%d | opt_y=%d | unopt_y=%d | match=%b |",
            $time, clocks, in, out_opt, out_unopt, tb_match);

        total_inputs = total_inputs + 1;

        if (total_inputs >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %1d out of %1d samples", errors, total_inputs);
            $display("Simulation finished at %0d ps", $time);
            $finish;
        end
    end

    initial begin
        #1000000
        $display("TIMEOUT");
        $finish;
    end

endmodule
