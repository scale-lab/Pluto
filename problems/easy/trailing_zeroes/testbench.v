// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.

`timescale 1 ps / 1 ps

module stimulus_gen (
    input  wire        clk,
    output reg [31:0]   din
);
    initial din = 0;

    always @(posedge clk) begin
        din <= $random;
    end
endmodule


module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk;

    wire [5:0] dout_opt, dout_unopt;
    wire [31:0] din;

    integer errors = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, din, dout_opt, dout_unopt);
    end

    stimulus_gen stimulus (
        .clk(clk),
        .din(din)
    );

    wire tb_match;
    assign tb_match = (dout_opt === dout_unopt);

    opt_model opt_model (
        .din(din),
        .dout(dout_opt)
    );

    unopt_model unopt_model (
        .din(din),
        .dout(dout_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;
        if (!tb_match) begin
            errors = errors + 1;
        end
        
        $display("Time=%0t | Cycle=%0d | din=%h | opt=%h | unopt=%h | match=%b",
            $time, clocks, din, dout_opt, dout_unopt, tb_match);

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
