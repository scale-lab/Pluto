// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps / 1 ps

module stimulus_gen (
    input clk,
    input resetn,
    output reg signed [7:0] in_0,
    output reg signed [7:0] in_1
);
    initial begin
        in_0 = 0;
        in_1 = 0;
    end

    always @(posedge clk) begin
        if (!resetn) begin
            in_0 <= 0;
            in_1 <= 0;
        end else begin
            in_0 <= $random;
            in_1 <= $random;
        end
    end
endmodule

module tb_polynomial_5();

    reg clk = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;

    wire signed [7:0] in_0, in_1;
    wire signed [15:0] out_opt, out_unopt;

    integer errors = 0;
    integer clocks = 0;
    integer total_inputs = 0;
    integer total_cycles = 200;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, in_0, in_1, out_opt, out_unopt);
    end

    wire tb_match = (out_opt === out_unopt);

    stimulus_gen stim (
        .clk(clk),
        .resetn(resetn),
        .in_0(in_0),
        .in_1(in_1)
    );

    opt_model opt_model (
        .in_0(in_0),
        .in_1(in_1),
        .out(out_opt)
    );

    unopt_model unopt_model (
        .in_0(in_0),
        .in_1(in_1),
        .out(out_unopt)
    );

    initial begin
        resetn = 0;
        #20 resetn = 1;
    end

    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!tb_match) begin
            $display("MISMATCH @ cycle %0d | a=%d b=%d | opt_y=%d | unopt_y=%d",
                clocks, in_0, in_1, out_opt, out_unopt);
            errors = errors + 1;
        end else begin
            $display("MATCH @ cycle %0d | a=%d b=%d | opt_y=%d | unopt_y=%d",
                clocks, in_0, in_1, out_opt, out_unopt);
        end

        total_inputs = total_inputs + 1;

        if (total_inputs >= total_cycles) begin
            $finish;
        end
    end

    initial begin
        #1000000
        $display("TIMEOUT");
        $finish;
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
