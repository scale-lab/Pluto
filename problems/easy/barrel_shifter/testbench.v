// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps 

module stimulus_gen (
    input  wire       clk,
    output reg  [7:0] in,
    output reg  [2:0] ctrl    
);
    initial begin
        in   = 8'h00;
        ctrl = 3'b000;
    end

    always @(posedge clk) begin
        in   <= $random;
        ctrl <= $random;
    end
endmodule

module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk; 

    wire [7:0] in;
    wire [2:0] ctrl;
    wire [7:0] out_opt;
    wire [7:0] out_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, in, ctrl, out_opt, out_unopt);
    end

    wire tb_match;
    assign tb_match = (out_opt === out_unopt);

    stimulus_gen stim1 (
        .clk  (clk),
        .in   (in),
        .ctrl (ctrl)
    );


    opt_model dut_opt (
        .in   (in),
        .ctrl (ctrl),
        .out  (out_opt)
    );

    unopt_model dut_unopt (
        .in   (in),
        .ctrl (ctrl),
        .out  (out_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | in=%02h ctrl=%03b | opt=%02h unopt=%02h | match=%b",
                 $time, clocks, in, ctrl, out_opt, out_unopt, tb_match);
        $display("------------------------------");

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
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
