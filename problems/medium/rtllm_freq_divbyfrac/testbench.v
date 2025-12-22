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
    integer total_cycles = 500; 

    integer opt_edges = 0;
    integer unopt_edges = 0;
    reg clk_div_opt_prev = 0;
    reg clk_div_unopt_prev = 0;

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
    opt_model #(.MUL2_DIV_CLK(6)) opt_model (
        .clk(clk),
        .rst_n(rst_n),
        .clk_div(clk_div_opt)
    );

    unopt_model #(.MUL2_DIV_CLK(6)) unopt_model (
        .clk(clk),
        .rst_n(rst_n),
        .clk_div(clk_div_unopt)
    );

    always @(posedge clk) begin
        if (rst_n) begin
            if (clk_div_opt !== clk_div_opt_prev) begin
                opt_edges = opt_edges + 1;
            end
            if (clk_div_unopt !== clk_div_unopt_prev) begin
                unopt_edges = unopt_edges + 1;
            end
            clk_div_opt_prev <= clk_div_opt;
            clk_div_unopt_prev <= clk_div_unopt;
        end
    end

    always @(posedge clk) begin
        clocks = clocks + 1;
        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end
        
        if (clocks % 10 == 0 || !tb_match || clocks <= 20) begin
            $display("Time=%0t | Cycle=%0d | rst_n=%b",
                     $time, clocks, rst_n);
            $display(" opt: clk_div=%b (edges=%0d)",
                     clk_div_opt, opt_edges);
            $display("unpt: clk_div=%b (edges=%0d)",
                     clk_div_unopt, unopt_edges);
            $display(" match=%b", tb_match);
            $display("------------------------------");
        end

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %1d out of %1d samples", errors, clocks);
            $display("Opt edges: %0d, Unopt edges: %0d", opt_edges, unopt_edges);
            $display("Expected frequency ratio: input_clk/6 = divided_clk");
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