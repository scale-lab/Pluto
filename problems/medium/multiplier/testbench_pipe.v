// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input clk,
    input resetn,
    output reg [7:0] in_0,
    output reg [7:0] in_1
);

    initial begin
        in_0 = 0;
        in_1 = 0;
    end

    always @(posedge clk) begin
        if (resetn) begin
            in_0 <= $random;
            in_1 <= $random;
        end
    end

endmodule

module tb();

    reg clk = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;

    wire [7:0] in_0, in_1;
    wire [15:0] out_opt;

    integer clocks = 0;
    integer errors = 0;
    integer errortime = 0;
    integer total_cycles = 200;

    pipelined_multiplier opt_model (
        .clk(clk),
        .rst(~resetn),
        .a(in_0),
        .b(in_1),
        .out(out_opt)
    );

    stimulus_gen stim (
        .clk(clk),
        .resetn(resetn),
        .in_0(in_0),
        .in_1(in_1)
    );

    reg [7:0] a_pipe [3:0];
    reg [7:0] b_pipe [3:0];

    always @(posedge clk) begin
        a_pipe[0] <= in_0;
        b_pipe[0] <= in_1;
        a_pipe[1] <= a_pipe[0];
        b_pipe[1] <= b_pipe[0];
        a_pipe[2] <= a_pipe[1];
        b_pipe[2] <= b_pipe[1];
        a_pipe[3] <= a_pipe[2];
        b_pipe[3] <= b_pipe[2];
    end

    wire [15:0] expected = a_pipe[3] * b_pipe[3];
    wire tb_match = (out_opt === expected);

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, in_0, in_1, out_opt);
        resetn = 0;
        #20 resetn = 1;
    end

    always @(posedge clk) begin
        clocks = clocks + 1;

        if (clocks >= 4) begin
            if (!tb_match) begin
                if (errors == 0) errortime = $time;
                errors = errors + 1;
                $display("❌ MISMATCH @ Time=%0t | a=%3d b=%3d | out=%5d | expected=%5d",
                         $time, a_pipe[3], b_pipe[3], out_opt, expected);
            end else begin
                $display("✅ MATCH    @ Time=%0t | a=%3d b=%3d | out=%5d",
                         $time, a_pipe[3], b_pipe[3], out_opt);
            end
        end

        if (clocks >= total_cycles) begin
            $display("\n✅ Simulation completed.");
            $display("Total mismatches: %d", errors);
            $display("Finished at time: %0t ps", $time);
            $finish;
        end
    end

    initial begin
        #1000000
        $display("⏱️ TIMEOUT");
        $finish;
    end

endmodule
