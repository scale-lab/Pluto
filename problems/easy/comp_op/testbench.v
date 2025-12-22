// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input  wire       clk,
    output reg  [7:0] a,
    output reg  [7:0] b
);
    initial begin
        a = 8'h00;
        b = 8'h00;
    end

    always @(posedge clk) begin
        a <= $random;
        b <= $random;
    end
endmodule


module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk; // 10 ps period

    wire [7:0] a, b;
    wire       greater_opt;
    wire       greater_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, a, b, greater_opt, greater_unopt);
    end

    wire tb_match;
    assign tb_match = (greater_opt === greater_unopt);

    stimulus_gen stim1 (
        .clk (clk),
        .a   (a),
        .b   (b)
    );

    // ------------- DUTs -------------
    opt_model dut_opt (
        .a(a),
        .b(b),
        .greater(greater_opt)
    );

    // NOTE: Provide your own unoptimized version for comparison
    unopt_model dut_unopt (
        .a(a),
        .b(b),
        .greater(greater_unopt)
    );

    // ------------- Monitor & finish conditions -------------
    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | a=%02h b=%02h | opt=%b unopt=%b | match=%b",
                 $time, clocks, a, b, greater_opt, greater_unopt, tb_match);
        $display("------------------------------");

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %0d out of %0d samples", errors, clocks);
            $display("Simulation finished at %0d ps", $time);
            $finish;
        end
    end

    // ------------- Hard timeout guard -------------
    initial begin
        #1000000
        $display("TIMEOUT");
        $finish();
    end

endmodule
