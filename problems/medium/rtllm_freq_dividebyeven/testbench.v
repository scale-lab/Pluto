// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps 

module stimulus_gen (
    input clk,
    output reg rst_n
);

    initial begin
        rst_n = 0;
        #100 rst_n = 1; 
    end

endmodule

module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk; 

    wire rst_n;
    wire clk_div_opt, clk_div_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst_n, clk_div_opt, clk_div_unopt);
    end

    wire tb_match;
    assign tb_match = (clk_div_opt === clk_div_unopt);

    stimulus_gen stim1 (
        .clk(clk),
        .rst_n(rst_n)
    );

    opt_model opt_model (
        .clk(clk),
        .rst_n(rst_n),
        .clk_div(clk_div_opt)
    );

    unopt_model unopt_model (
        .clk(clk),
        .rst_n(rst_n),
        .clk_div(clk_div_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;
        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end
        $display("Time=%0t | Cycle=%0d | rst_n=%b",
                 $time, clocks, rst_n);
        $display(" opt: clk_div=%b",
                 clk_div_opt);
        $display("unpt: clk_div=%b",
                 clk_div_unopt);
        $display(" match=%b", tb_match);
        $display("------------------------------");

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

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end
    
endmodule