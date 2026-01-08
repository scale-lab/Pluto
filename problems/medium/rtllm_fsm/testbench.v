// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns/1ns  
module stimulus_gen (
    input  wire clk,
    output reg  IN,
    output reg  RST  
);
    initial begin
        IN  = 1'b0;
        RST = 1'b1;  
        #1 RST = 1'b0;
    end

    always @(posedge clk) begin
        IN <= $random;

        if ((($random & 8'hFF) & 8'h1F) == 8'h00)
            RST <= 1'b1;
        else
            RST <= 1'b0;
    end
endmodule

module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk; 

    localparam integer TOTAL_CYCLES   = 600;
    localparam integer TOL            = 2;  

    wire IN, RST;
    wire MATCH_opt, MATCH_unopt;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);
    end

    stimulus_gen stim (
        .clk (clk),
        .IN  (IN),
        .RST (RST)
    );
    opt_model dut_opt (
        .IN   (IN),
        .CLK  (clk),
        .RST  (RST),
        .MATCH(MATCH_opt)
    );
    unopt_model dut_unopt (
        .IN   (IN),
        .CLK  (clk),
        .RST  (RST),
        .MATCH(MATCH_unopt)
    );
    integer cycle;
    initial cycle = 0;

    reg opt_d1, opt_d2;     
    reg unopt_d1, unopt_d2; 

    integer tolerant_mismatch;  
    integer strict_mismatch;    

    initial begin
        opt_d1 = 0; opt_d2 = 0;
        unopt_d1 = 0; unopt_d2 = 0;
        tolerant_mismatch = 0;
        strict_mismatch   = 0;
    end

    always @(posedge clk) begin
        cycle <= cycle + 1;

        opt_d2   <= opt_d1;
        opt_d1   <= MATCH_opt;
        unopt_d2 <= unopt_d1;
        unopt_d1 <= MATCH_unopt;

        if (MATCH_opt !== MATCH_unopt)
            strict_mismatch = strict_mismatch + 1;

        if (!(
            (MATCH_opt === MATCH_unopt) ||
            ((TOL >= 1) && (MATCH_opt === unopt_d1)) ||
            ((TOL >= 2) && (MATCH_opt === unopt_d2)) ||
            ((TOL >= 1) && (opt_d1    === MATCH_unopt)) ||
            ((TOL >= 2) && (opt_d2    === MATCH_unopt))
        )) begin
            tolerant_mismatch = tolerant_mismatch + 1;
            $display("TOL MISMATCH @ Time=%0t | Cycle=%0d | RST=%b IN=%b | opt=%b opt[-1]=%b opt[-2]=%b | unopt=%b unopt[-1]=%b unopt[-2]=%b",
                     $time, cycle, RST, IN, MATCH_opt, opt_d1, opt_d2, MATCH_unopt, unopt_d1, unopt_d2);
        end
        else begin
            $display("Time=%0t | Cycle=%0d | RST=%b IN=%b | opt=%b unopt=%b (ok within ±%0d)",
                     $time, cycle, RST, IN, MATCH_opt, MATCH_unopt, TOL);
        end

        if (cycle >= TOTAL_CYCLES) begin
            $display("------------------------------");
            $display("Cycle-agnostic summary (±%0d cycles):", TOL);
			$display("Total mismatches: %1d out of %1d samples", tolerant_mismatch, TOTAL_CYCLES);
            $display("  Strict same-cycle mismatches: %0d (info only)", strict_mismatch);
            $display("  Tolerant mismatches:          %0d / %0d cycles", tolerant_mismatch, TOTAL_CYCLES);
            $display("Simulation finished at %0t", $time);
            $finish;
        end
    end

    initial begin
        #2000000
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
