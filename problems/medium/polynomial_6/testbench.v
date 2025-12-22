// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps / 1 ps


module stimulus_gen (
    input  wire        clk,
    input  wire        resetn,
    output reg  signed [7:0] x,
    output reg  signed [7:0] a2,
    output reg  signed [7:0] a1,
    output reg  signed [7:0] a0
);
    initial begin
        x  = '0;
        a2 = '0;
        a1 = '0;
        a0 = '0;
    end

    always @(posedge clk) begin
        if (!resetn) begin
            x  <= '0;
            a2 <= '0;
            a1 <= '0;
            a0 <= '0;
        end else begin
            x  <= $random;
            a2 <= $random;
            a1 <= $random;
            a0 <= $random;
        end
    end
endmodule




module tb();

    reg clk    = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;  

    wire signed [7:0] x;
    wire signed [7:0] a2;
    wire signed [7:0] a1;
    wire signed [7:0] a0;

    wire signed [16:0] out_opt;
    wire signed [16:0] out_unopt;

    integer errors       = 0;
    integer errortime    = 0;
    integer clocks       = 0;
    integer total_inputs = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, x, a2, a1, a0, out_opt, out_unopt);
    end

    stimulus_gen stim (
        .clk   (clk),
        .resetn(resetn),
        .x     (x),
        .a2    (a2),
        .a1    (a1),
        .a0    (a0)
    );

  

    opt_model #(.W(8)) opt_model_i (
        .x (x),
        .a2(a2),
        .a1(a1),
        .a0(a0),
        .y (out_opt)
    );

    unopt_model #(.W(8)) unopt_model_i (
        .x (x),
        .a2(a2),
        .a1(a1),
        .a0(a0),
        .y (out_unopt)
    );

    wire tb_match_pair  = (out_opt  === out_unopt);

    initial begin
        resetn = 0;
        #20 resetn = 1;
    end

    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!(tb_match_pair)) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | x=%0d a2=%0d a1=%0d a0=%0d | opt=%0d unopt=%0d | opt==unopt=%b",
                 $time, clocks, x, a2, a1, a0, out_opt, out_unopt,
                 tb_match_pair);

        total_inputs = total_inputs + 1;

        if (total_inputs >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %0d out of %0d samples", errors, total_inputs);
            $display("Total mismatches vs ref: %1d out of %1d samples", errors, total_inputs);
            $display("Simulation finished at %0d ps", $time);
            $finish;
        end
    end

    initial begin
        #1000000
        $display("TIMEOUT");
        $finish;
    end

endmodule
