// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input clk,
    input resetn,
    output reg signed [15:0] in_0
);
    integer idx;

    initial begin
        in_0 = 16'sd0;
        idx  = 0;
    end

    always @(posedge clk) begin
        if (!resetn) begin
            in_0 <= 16'sd0;
            idx  <= 0;
        end else begin
            case (idx)
                0: in_0 <= 16'sh7FFF;  
                1: in_0 <= 16'sh4000;
                2: in_0 <= 16'sh0001;
                3: in_0 <= 16'sh0000;
                4: in_0 <= -16'sd1;
                default: in_0 <= $random;
            endcase
            idx <= idx + 1;
        end
    end
endmodule


module tb();

    reg clk = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;

    wire signed [15:0] in_0;
    wire signed [7:0] out_opt, out_unopt;

    integer errors = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, in_0, out_opt, out_unopt);
    end

    wire tb_match;
    assign tb_match = (out_opt === out_unopt);

    stimulus_gen stim1 (
        .clk(clk),
        .resetn(resetn),
        .in_0(in_0)
    );

    opt_model opt_model (
        .in_0(in_0),
        .out(out_opt)
    );

    unopt_model unopt_model (
        .in_0(in_0),
        .out(out_unopt)
    );

    initial begin
        resetn = 0;
        #20 resetn = 1;
    end

    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!tb_match) begin
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | resetn=%b | in_0=%d | opt_out=%d | unopt_out=%d | match=%b",
            $time, clocks, resetn, in_0, out_opt, out_unopt, tb_match);

        if (clocks >= total_cycles) begin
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
