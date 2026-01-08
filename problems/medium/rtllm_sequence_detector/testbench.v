// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns/1ps

module stimulus_gen (
    input  wire clk,
    output reg  data_in,
    output reg  rst_n
);
    initial begin
        data_in = 1'b0;
        rst_n   = 1'b0;
        #20 rst_n = 1'b1;  
    end

    always @(posedge clk) begin
        data_in <= $random;  
        if ((($random & 8'hFF) & 8'h3F) == 0)
            rst_n <= 1'b0;
        else
            rst_n <= 1'b1;
    end
endmodule

module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk;

    wire data_in, rst_n;
    stimulus_gen stim (
        .clk    (clk),
        .data_in(data_in),
        .rst_n  (rst_n)
    );

    wire match_opt, match_unopt;

    opt_model dut_opt (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(data_in),
        .sequence_detected(match_opt)
    );

    unopt_model dut_unopt (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(data_in),
        .sequence_detected(match_unopt)
    );

    integer cycle;
    initial cycle = 0;

    reg opt_d1, opt_d2;
    reg unopt_d1, unopt_d2;

    integer strict_mismatch, tolerant_mismatch;
    initial begin
        opt_d1 = 0; opt_d2 = 0;
        unopt_d1 = 0; unopt_d2 = 0;
        strict_mismatch = 0;
        tolerant_mismatch = 0;
    end

    always @(posedge clk) begin
        cycle <= cycle + 1;

        opt_d2   <= opt_d1;
        opt_d1   <= match_opt;
        unopt_d2 <= unopt_d1;
        unopt_d1 <= match_unopt;

        if (match_opt !== match_unopt)
            strict_mismatch = strict_mismatch + 1;

        if (!(
            (match_opt === match_unopt) ||
            (match_opt === unopt_d1)    ||
            (opt_d1   === match_unopt)
        )) begin
            tolerant_mismatch = tolerant_mismatch + 1;
            $display("Mismatch (tolerant) @ cycle %0d: opt=%b unopt=%b", 
                     cycle, match_opt, match_unopt);
        end else begin
            $display("Cycle %0d OK (opt=%b unopt=%b)", cycle, match_opt, match_unopt);
        end

        if (cycle == 300) begin
            $display("--------------------------");
            $display("Simulation done after %0d cycles", cycle);
			$display("Total mismatches: %1d out of %1d samples", tolerant_mismatch, cycle);
            $display("Strict mismatches   : %0d", strict_mismatch);
            $display("Tolerant mismatches : %0d", tolerant_mismatch);
            $finish;
        end
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
