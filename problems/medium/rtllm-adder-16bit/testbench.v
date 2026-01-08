// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input  wire        clk,
    output reg  [15:0] a,
    output reg  [15:0] b,
    output reg         Cin
);
    initial begin
        a   = 16'h0000;
        b   = 16'h0000;
        Cin = 1'b0;
    end

    always @(posedge clk) begin
        a   <= $random;
        b   <= $random;
        Cin <= $random;
    end
endmodule

module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk;

    wire [15:0] a, b;
    wire        Cin;
    wire [15:0] y_opt, y_unopt;
    wire        Co_opt, Co_unopt;

    integer errors = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, a, b, Cin, y_opt, Co_opt, y_unopt, Co_unopt);
    end

    wire tb_match;
    assign tb_match = ({Co_opt, y_opt} === {Co_unopt, y_unopt});

    stimulus_gen stim1 (
        .clk (clk),
        .a   (a),
        .b   (b),
        .Cin (Cin)
    );

    opt_model dut_opt (
        .a(a),
        .b(b),
        .Cin(Cin),
        .y(y_opt),
        .Co(Co_opt)
    );

    unopt_model dut_unopt (
        .a(a),
        .b(b),
        .Cin(Cin),
        .y(y_unopt),
        .Co(Co_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!tb_match) begin
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | a=%04h b=%04h Cin=%b | opt={Co=%b,y=%04h} unopt={Co=%b,y=%04h} | match=%b",
                 $time, clocks, a, b, Cin,
                 Co_opt, y_opt, Co_unopt, y_unopt, tb_match);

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
