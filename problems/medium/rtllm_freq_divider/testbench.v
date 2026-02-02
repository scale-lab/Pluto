// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns/1ps

module stimulus_gen (
    input  clk,
    output reg RST
);
    initial begin
        RST = 1'b1;
        #35 RST = 1'b0;
    end
endmodule

module tb;

    reg CLK_in = 1'b0;
    initial forever #5 CLK_in = ~CLK_in;

    wire RST;
    stimulus_gen stim1 (
        .clk(CLK_in),
        .RST(RST)
    );

    wire o_CLK50, o_CLK10, o_CLK1;
    wire u_CLK50, u_CLK10, u_CLK1;

    opt_model dut_opt (
        .CLK_in (CLK_in),
        .RST    (RST),
        .CLK_50 (o_CLK50),
        .CLK_10 (o_CLK10),
        .CLK_1  (o_CLK1)
    );

    unopt_model dut_unopt (
        .CLK_in (CLK_in),
        .RST    (RST),
        .CLK_50 (u_CLK50),
        .CLK_10 (u_CLK10),
        .CLK_1  (u_CLK1)
    );

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, tb, CLK_in, RST, o_CLK50, o_CLK10, o_CLK1, u_CLK50, u_CLK10, u_CLK1);
    end

    wire match_50, match_10, match_1;
    assign match_50 = (o_CLK50 === u_CLK50);
    assign match_10 = (o_CLK10 === u_CLK10);
    assign match_1  = (o_CLK1  === u_CLK1);

    wire tb_match;
    assign tb_match = match_50 & match_10 & match_1;

    integer cycles       = 0;
    integer total_cycles = 2000;

    integer errors_total   = 0;
    integer err_50         = 0;
    integer err_10         = 0;
    integer err_1          = 0;
    integer first_err_time = 0;

    always @(posedge CLK_in) begin
        // if you only want to compare after reset deasserts
        if (!RST) begin
            cycles = cycles + 1;

            if (!match_50) begin
                if (errors_total == 0) first_err_time = $time;
                errors_total = errors_total + 1;
                err_50       = err_50 + 1;
            end

            if (!match_10) begin
                if (errors_total == 0) first_err_time = $time;
                errors_total = errors_total + 1;
                err_10       = err_10 + 1;
            end

            if (!match_1) begin
                if (errors_total == 0) first_err_time = $time;
                errors_total = errors_total + 1;
                err_1        = err_1 + 1;
            end

            $display("t=%0t | cyc=%0d | RST=%b | match={/2=%b /10=%b /100=%b} ALL=%b",
                     $time, cycles, RST, match_50, match_10, match_1, tb_match);
            $display(" opt : {/2=%b /10=%b /100=%b}", o_CLK50, o_CLK10, o_CLK1);
            $display("unopt: {/2=%b /10=%b /100=%b}", u_CLK50, u_CLK10, u_CLK1);
            $display("------------------------------");

            if (cycles >= total_cycles) begin
                $finish;
            end
        end
    end

    initial begin
        #5_000_000;
        errors_total = errors_total + 1;
        $display("TIMEOUT");
        $finish;
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors_total, cycles);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
