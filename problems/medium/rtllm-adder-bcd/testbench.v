// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps 

module stimulus_gen (
    input  wire       clk,
    output reg  [3:0] A,
    output reg  [3:0] B,
    output reg        Cin
);
    function [3:0] to_bcd;
        integer r;
        begin
            r = $random;
            to_bcd = r[3:0];            
            if (to_bcd > 4'd9) to_bcd = to_bcd - 4'd10; 
        end
    endfunction

    initial begin
        A   = 4'd0;
        B   = 4'd0;
        Cin = 1'b0;
    end

    always @(posedge clk) begin
        A   <= to_bcd();
        B   <= to_bcd();
        Cin <= $random;
    end
endmodule

module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk; 

    wire [3:0] A, B;
    wire       Cin;

    wire [3:0] Sum_opt,   Sum_unopt;
    wire       Cout_opt,  Cout_unopt;

    integer errors = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, A, B, Cin, Sum_opt, Cout_opt, Sum_unopt, Cout_unopt);
    end

    wire tb_match;
    assign tb_match = ({Cout_opt,  Sum_opt}  ===
                       ({Cout_unopt, Sum_unopt}));

    stimulus_gen stim1 (
        .clk (clk),
        .A   (A),
        .B   (B),
        .Cin (Cin)
    );

    opt_model dut_opt (
        .A   (A),
        .B   (B),
        .Cin (Cin),
        .Sum (Sum_opt),
        .Cout(Cout_opt)
    );

    unopt_model dut_unopt (
        .A   (A),
        .B   (B),
        .Cin (Cin),
        .Sum (Sum_unopt),
        .Cout(Cout_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!tb_match) begin
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | A=%1d B=%1d Cin=%b | opt:  Sum=%1d Cout=%b | unopt: Sum=%1d Cout=%b | match=%b",
                 $time, clocks, A, B, Cin, Sum_opt, Cout_opt, Sum_unopt, Cout_unopt, tb_match);
    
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
