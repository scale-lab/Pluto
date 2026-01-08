// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps 

module stimulus_gen (
    input  wire        clk,
    output reg  [15:0] A,
    output reg  [7:0]  B
);
    integer tmp;

    initial begin
        A = 16'h0000;
        B = 8'h01; 
    end

    always @(posedge clk) begin
        A <= $random;

        tmp = $random;
        if ((tmp & 8'hFF) == 8'h00) tmp = 8'h01;
        B <= tmp[7:0];
    end
endmodule

module tb();
    reg clk = 0;
    initial forever #5 clk = ~clk; 

    wire [15:0] A;
    wire [7:0]  B;

    wire [15:0] q_opt, q_unopt;   
    wire [15:0] r_opt, r_unopt;   

    integer errors      = 0;
    integer clocks      = 0;
    integer total_cycles = 200;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, A, B, q_opt, r_opt, q_unopt, r_unopt);
    end

    wire tb_match;
    assign tb_match = ({q_opt, r_opt} === {q_unopt, r_unopt});

    stimulus_gen stim1 (
        .clk (clk),
        .A   (A),
        .B   (B)
    );

    opt_model dut_opt (
        .A     (A),
        .B     (B),
        .result(q_opt),
        .odd   (r_opt)
    );
    unopt_model dut_unopt (
        .A     (A),
        .B     (B),
        .result(q_unopt),
        .odd   (r_unopt)
    );
    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | A=%04h B=%02h | opt={Q=%04h,R=%04h} unopt={Q=%04h,R=%04h} | match=%b",
                 $time, clocks, A, B, q_opt, r_opt, q_unopt, r_unopt, tb_match);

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

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end
endmodule
