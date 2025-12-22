// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps // time unit and precision for simulator

module stimulus_gen (
    input clk,
    output reg [7:0] din
);

    initial begin
        din = 0;
    end

    always @(posedge clk) begin
        din <= $random;
    end
    
endmodule

module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk; 

    wire [7:0] din;
    wire [17:0] dout_opt, dout_unopt;
    wire run_opt, run_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, din, dout_opt, dout_unopt, run_opt, run_unopt);
    end

    wire tb_match;
    assign tb_match = (dout_opt === dout_unopt) && (run_opt === run_unopt);

    stimulus_gen stim1 (
        .clk(clk),
        .din(din)
    );

    opt_model opt_model_inst (
        .din(din),
        .clk(clk),
        .resetn(1'b1),
        .dout(dout_opt),
        .run(run_opt)
    );

    unopt_model unopt_model_inst (
        .din(din),
        .clk(clk),
        .resetn(1'b1),
        .dout(dout_unopt),
        .run(run_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;
        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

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
