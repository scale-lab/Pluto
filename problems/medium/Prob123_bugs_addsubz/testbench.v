// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns / 1ps

// Stimulus generation module
module stimulus_gen (
    input  wire       clk,
    output reg  [7:0] a,
    output reg  [7:0] b,
    output reg        do_sub    
);
    initial begin
        a      = 8'h00;
        b      = 8'h00;
        do_sub = 1'b0;
    end

    always @(posedge clk) begin
        a      <= $random;
        b      <= $random;
        do_sub <= $random;
    end
endmodule

module testbench;
    reg        clk = 0;
    wire       do_sub;
    wire [7:0] a, b;
    wire [7:0] unopt_out, opt_out;
    wire       unopt_zero, opt_zero;

    initial forever #5 clk = ~clk;

    stimulus_gen stim (
        .clk    (clk),
        .a      (a),
        .b      (b),
        .do_sub (do_sub)
    );

    unopt_model UUT_unopt (
        .do_sub(do_sub), .a(a), .b(b),
        .out(unopt_out), .result_is_zero(unopt_zero)
    );

    opt_model UUT_opt (
        .do_sub(do_sub), .a(a), .b(b),
        .out(opt_out), .result_is_zero(opt_zero)
    );

    integer errors = 0, clocks = 0;
    integer total_cycles = 200;

    wire tb_match;
    assign tb_match = (unopt_out === opt_out) && (unopt_zero === opt_zero);

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, do_sub, a, b, unopt_out, opt_out, unopt_zero, opt_zero);
    end

    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!tb_match) begin
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | do_sub=%0d a=%02h b=%02h | unopt_out=%02h opt_out=%02h unopt_zero=%0d opt_zero=%0d | match=%b",
                 $time, clocks, do_sub, a, b, unopt_out, opt_out, unopt_zero, opt_zero, tb_match);

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %0d out of %0d samples", errors, clocks);
            $display("Simulation finished at %0t", $time);
            $finish;
        end
    end

    initial begin
        #1000000
        $display("TIMEOUT");
        $finish();
    end
endmodule