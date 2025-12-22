// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps / 1 ps

module stimulus_gen (
    input clk,
    input resetn,
    output reg [7:0] x0,
    output reg [7:0] x1,
    output reg [7:0] x2,
    output reg [7:0] x3
);

    initial begin
        x0 = 0;
        x1 = 0;
        x2 = 0;
        x3 = 0;
    end

    always @(posedge clk) begin
        if (resetn) begin
            x0 <= $random;
            x1 <= $random;
            x2 <= $random;
            x3 <= $random;
        end
    end

endmodule

module tb();

    reg clk = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;

    wire [7:0] x0, x1, x2, x3;
    wire [7:0] out_opt, out_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    reg [7:0] x0_d1, x1_d1, x2_d1, x3_d1;
    reg [7:0] x0_d2, x1_d2, x2_d2, x3_d2;
    reg [7:0] expected_max;

    always @(posedge clk) begin
		expected_max <= (x0_d2 > x1_d2 ? x0_d2 : x1_d2) > (x2_d2 > x3_d2 ? x2_d2 : x3_d2) ?
						(x0_d2 > x1_d2 ? x0_d2 : x1_d2) : (x2_d2 > x3_d2 ? x2_d2 : x3_d2);

		x0_d2 <= x0_d1; x1_d2 <= x1_d1; x2_d2 <= x2_d1; x3_d2 <= x3_d1;
		x0_d1 <= x0;    x1_d1 <= x1;    x2_d1 <= x2;    x3_d1 <= x3;
	end

    wire tb_match;
    assign tb_match = (out_opt === out_unopt);

    stimulus_gen stim (
        .clk(clk),
        .resetn(resetn),
        .x0(x0),
        .x1(x1),
        .x2(x2),
        .x3(x3)
    );

    opt_model opt_model (
        .clk(clk),
        .rst(~resetn),
        .x0(x0),
        .x1(x1),
        .x2(x2),
        .x3(x3),
        .max_value(out_opt)
    );

    unopt_model unopt_model (
        .clk(clk),
        .rst(~resetn),
        .x0(x0),
        .x1(x1),
        .x2(x2),
        .x3(x3),
        .max_value(out_unopt)
    );

    initial begin
        resetn = 0;
        #20 resetn = 1;
    end

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, x0, x1, x2, x3, out_opt, out_unopt, expected_max);
    end

    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!tb_match && resetn) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | resetn=%b | x0=%3d x1=%3d x2=%3d x3=%3d | opt_out=%3d | ref_out=%3d | expected=%3d | match=%b",
            $time, clocks, resetn, x0_d2, x1_d2, x2_d2, x3_d2, out_opt, out_unopt, expected_max, tb_match);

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
