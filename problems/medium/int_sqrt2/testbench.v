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
    reg [3:0] state;

    initial begin
        in_0 = 0;
        state = 0;
    end

    always @(posedge clk) begin
        if (!resetn) begin
            state <= 0;
            in_0 <= 0;
        end else begin
            case (state)
                0: in_0 <= -1; 
                1: in_0 <= 0;        
                2: in_0 <= 1;
                3: in_0 <= 4;
                4: in_0 <= 9;
                5: in_0 <= 16;
                6: in_0 <= 25;
                7: in_0 <= 100;
                8: in_0 <= 255;
                9: in_0 <= 1024;
                default: in_0 <= $random; 
            endcase

            if (state < 20)
                state <= state + 1;
        end
    end
endmodule

module tb();

    reg clk = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;

    wire signed [15:0] in_0;
    wire signed [7:0] out_opt, out_unopt;
    wire tb_match;

    assign tb_match = (out_opt === out_unopt);

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, in_0, out_opt, out_unopt, tb_match);
    end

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
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | in_0=%0d | opt_out=%0d | unopt_out=%0d | match=%b",
            $time, clocks, in_0, out_opt, out_unopt, tb_match);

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
