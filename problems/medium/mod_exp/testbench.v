// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input  clk,
    input  resetn,
    output reg [3:0] in_0,
    output reg [3:0] in_1,
    output reg [3:0] in_2
);
    initial begin
        in_0 = 4'd0;
        in_1 = 4'd0;
        in_2 = 4'd0;
    end

    always @(posedge clk) begin
        if (resetn) begin
            in_0 <= $urandom_range(0, 15); 
            in_1 <= $urandom_range(0, 15); 
            in_2 <= $urandom_range(1, 15); 
        end
    end
endmodule

module tb();
    reg clk = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;

    wire [3:0] in_0, in_1, in_2;
    wire [3:0] out_opt, out_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);
    end

    wire tb_match = (out_opt === out_unopt);

    stimulus_gen stim1 (
        .clk   (clk),
        .resetn(resetn),
        .in_0  (in_0),
        .in_1  (in_1),
        .in_2  (in_2)
    );

    opt_model u_opt_model (
        .in_0(in_0),
        .in_1(in_1),
        .in_2(in_2),
        .out (out_opt)
    );

    unopt_model u_unopt_model (
        .in_0(in_0),
        .in_1(in_1),
        .in_2(in_2),
        .out (out_unopt)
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

        $display("Time=%0t | Cycle=%0d | resetn=%b | base=%0d (0x%h) | exp=%0d (0x%h) | mod=%0d (0x%h) | opt_out=%0d (0x%h) | unopt_out=%0d (0x%h) | match=%b",
                 $time, clocks, resetn,
                 in_0, in_0, in_1, in_1, in_2, in_2,
                 out_opt, out_opt, out_unopt, out_unopt, tb_match);

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %0d out of %0d samples", errors, clocks);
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
