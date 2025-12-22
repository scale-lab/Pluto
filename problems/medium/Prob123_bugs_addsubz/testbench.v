// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns / 1ps

module testbench;
    reg        do_sub;
    reg  [7:0] a, b;
    wire [7:0] unopt_out, opt_out;
    wire       unopt_zero, opt_zero;

    unopt_model UUT_unopt (
        .do_sub(do_sub), .a(a), .b(b),
        .out(unopt_out), .result_is_zero(unopt_zero)
    );

    opt_model UUT_opt (
        .do_sub(do_sub), .a(a), .b(b),
        .out(opt_out), .result_is_zero(opt_zero)
    );

    integer i, j;
    integer errors = 0, clocks = 0;

    task automatic checks;
        reg pass;
    begin
        clocks = clocks + 1;
        pass = (unopt_out === opt_out) && (unopt_zero === opt_zero);

        if (!pass) errors = errors + 1;

        if (pass)
            $display("%0t ns  do_sub=%0d  a=%02h  b=%02h  | unopt_out=%02h opt_out=%02h  unopt_zero=%0d opt_zero=%0d  | PASS",
                     $time, do_sub, a, b, unopt_out, opt_out, unopt_zero, opt_zero);
        else
            $display("%0t ns  do_sub=%0d  a=%02h  b=%02h  | unopt_out=%02h opt_out=%02h  unopt_zero=%0d opt_zero=%0d  | FAIL",
                     $time, do_sub, a, b, unopt_out, opt_out, unopt_zero, opt_zero);
    end
    endtask

    initial begin
        $display("time        do_sub  a   b   | unopt_out opt_out  unopt_zero opt_zero | RESULT");
        for (i = 0; i < 256; i = i + 1) begin
            a = i[7:0];
            for (j = 0; j < 256; j = j + 1) begin
                b = j[7:0];

                do_sub = 1'b0; #1; checks();

                do_sub = 1'b1; #1; checks();
            end
        end

        $display("-----------------------------------------------------------------------");
        if (errors == 0) $display("All test cases passed.");
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0t", $time);
        $finish;
    end
endmodule
