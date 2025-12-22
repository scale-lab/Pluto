// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input clk,
    output reg sel,
    output reg [7:0] a1, b1, a2, b2
);

    initial begin
        sel = 0;
        a1 = 0;
        b1 = 0;
        a2 = 0;
        b2 = 0;
    end

    always @(posedge clk) begin
        sel <= $random;
        a1 <= $random;
        b1 <= $random;
        a2 <= $random;
        b2 <= $random;
    end
    
endmodule

module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk;

    wire sel;
    wire [7:0] a1, b1, a2, b2;
    wire [15:0] result_opt, result_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, sel, a1, b1, a2, b2, result_opt, result_unopt);
    end

    wire tb_match;
    assign tb_match = (result_opt === result_unopt);

    stimulus_gen stim1 (
        .clk(clk),
        .sel(sel),
        .a1(a1),
        .b1(b1),
        .a2(a2),
        .b2(b2)
    );

    opt_model opt_model (
        .clk(clk),
        .sel(sel),
        .a1(a1),
        .b1(b1),
        .a2(a2),
        .b2(b2),
        .result(result_opt)
    );

    unopt_model unopt_model (
        .clk(clk),
        .sel(sel),
        .a1(a1),
        .b1(b1),
        .a2(a2),
        .b2(b2),
        .result(result_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;
        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end
        $display("Time=%0t | Cycle=%0d | sel=%b | a1=%h b1=%h | a2=%h b2=%h | result_opt=%h | result_unopt=%h | match=%b",
                 $time, clocks, sel, a1, b1, a2, b2, result_opt, result_unopt, tb_match);
                 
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