// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.

`timescale 1 ps/1 ps

module stimulus_gen (
    input  clk,
    output reg test_rst
);

    initial begin
        test_rst = 1;
        #100 test_rst = 0;

        #50000 test_rst = 1;
        #50    test_rst = 0;
    end

endmodule


module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk;

    wire test_rst;
    wire [5:0] hours_opt, mins_opt, secs_opt;
    wire [5:0] hours_unopt, mins_unopt, secs_unopt;

    integer errors = 0;
    integer clocks = 0;
    integer total_cycles = 10000;

    reg [5:0] prev_secs  = 0;
    reg [5:0] prev_mins  = 0;
    reg [5:0] prev_hours = 0;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, test_rst,
                  hours_opt, mins_opt, secs_opt,
                  hours_unopt, mins_unopt, secs_unopt);
    end

    wire tb_match;
    assign tb_match =
        ({hours_opt, mins_opt, secs_opt} ===
         {hours_unopt, mins_unopt, secs_unopt});

    stimulus_gen stim1 (
        .clk(clk),
        .test_rst(test_rst)
    );

    opt_model opt_calendar (
        .CLK   (clk),
        .RST   (test_rst),
        .Hours (hours_opt),
        .Mins  (mins_opt),
        .Secs  (secs_opt)
    );

    unopt_model unopt_calendar (
        .CLK   (clk),
        .RST   (test_rst),
        .Hours (hours_unopt),
        .Mins  (mins_unopt),
        .Secs  (secs_unopt)
    );


    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!tb_match && !test_rst) begin
            errors = errors + 1;
            $display("ERROR at time %0t: Mismatch detected!", $time);
        end

        if ((clocks % 100 == 0) ||
            (secs_opt  != prev_secs) ||
            (mins_opt  != prev_mins) ||
            (hours_opt != prev_hours) ||
            !tb_match) begin

            $display("Time=%0t | Cycle=%0d | RST=%b",
                     $time, clocks, test_rst);

            $display("  Optimized:   %02d:%02d:%02d",
                     hours_opt, mins_opt, secs_opt);

            $display("  Unoptimized: %02d:%02d:%02d",
                     hours_unopt, mins_unopt, secs_unopt);

            $display("  Match=%b", tb_match);

            $display("------------------------------");

            prev_secs  = secs_opt;
            prev_mins  = mins_opt;
            prev_hours = hours_opt;
        end

        if (clocks >= total_cycles)
            $finish;
    end

    initial begin
        #10000000
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
