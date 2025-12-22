// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input clk,
    input resetn,
    output reg signed [7:0] in_0
);
    reg [3:0] testcase_index;
    reg [7:0] testcases [0:9];

    initial begin
        testcases[0] = -1;
        testcases[1] = 0;
        testcases[2] = 1;
        testcases[3] = 2;
        testcases[4] = 3;
        testcases[5] = 4;
        testcases[6] = 5;
        testcases[7] = 10;
        testcases[8] = 12;
        testcases[9] = 15;

        in_0 = 0;
        testcase_index = 0;
    end

    always @(posedge clk) begin
        if (!resetn)
            in_0 <= 0;
        else if (testcase_index < 10)
            in_0 <= testcases[testcase_index++];
        else
            in_0 <= $random; 
    end
endmodule


module tb();

    reg clk = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;

    wire signed [7:0] in_0;
    wire signed [15:0] dout_opt, dout_unopt;

    integer clocks = 0;
    integer errors = 0;
    integer errortime = 0;
    integer total_cycles = 200;

    wire tb_match;
    assign tb_match = (dout_opt === dout_unopt);

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, in_0, dout_opt, dout_unopt);
    end

    stimulus_gen stim (
        .clk(clk),
        .resetn(resetn),
        .in_0(in_0)
    );

    opt_model opt_model (
        .in_0(in_0),
        .out(dout_opt)
    );

    unopt_model unopt_model (
        .in_0(in_0),
        .out(dout_unopt)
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

        $display("Time=%0t | Cycle=%0d | resetn=%b | in_0=%0d | opt_out=%0d | unopt_out=%0d | match=%b",
            $time, clocks, resetn, in_0, dout_opt, dout_unopt, tb_match);

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %1d out of %1d samples", errors, clocks);
            $finish;
        end
    end

    initial begin
        #1000000
        $display("TIMEOUT");
        $finish;
    end

endmodule
