// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input  logic clk,
    output logic rst_n
);
    initial begin
        rst_n = 1'b0;
        #100 rst_n = 1'b1;
    end
endmodule

module tb;

    logic clk = 1'b0;
    initial forever #5 clk = ~clk;

    localparam int unsigned NUM_DIV = 5;

    logic rst_n;
    logic clk_div_opt, clk_div_unopt;

    int errors      = 0;
    int errortime   = 0;
    int clocks      = 0;
    int total_cycles = 200;

    wire tb_match = (clk_div_opt === clk_div_unopt);


    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);
    end

    stimulus_gen stim1 (
        .clk  (clk),
        .rst_n(rst_n)
    );

    opt_model #(.NUM_DIV(NUM_DIV)) u_opt (
        .clk    (clk),
        .rst_n  (rst_n),
        .clk_div(clk_div_opt)
    );

    unopt_model #(.NUM_DIV(NUM_DIV)) u_unopt (
        .clk    (clk),
        .rst_n  (rst_n),
        .clk_div(clk_div_unopt)
    );


    always @(posedge clk) begin
        clocks = clocks + 1;

        if (rst_n && !tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | rst_n=%b", $time, clocks, rst_n);
        $display(" opt : clk_div=%b", clk_div_opt);
        $display("unopt: clk_div=%b", clk_div_unopt);
        $display(" match=%b", tb_match);
        $display("------------------------------");

        if (clocks >= total_cycles) begin
            $finish;
        end
    end

    initial begin
        #1000000;
        errors = errors + 1;
        $display("TIMEOUT");
        $finish;
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
