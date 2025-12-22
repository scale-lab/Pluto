// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns / 1ps

module tb();
    reg s;
    reg [31:0] A, B, C, D;
    wire [32:0] dout_opt, dout_unopt;
    
    integer errors = 0;
    integer clocks = 0;
    integer total_cycles = 200;
    
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, s, A, B, C, D, dout_opt, dout_unopt);
    end
    
    initial begin
        repeat(total_cycles) begin
            #5 s = $random;
            A = $random;
            B = $random;
            C = $random;
            D = $random;
        end
    end
    
    opt_model opt_model_inst (
        .s(s),
        .A(A),
        .B(B),
        .C(C),
        .D(D),
        .Z(dout_opt)
    );
    
    unopt_model unopt_model_inst (
        .s(s),
        .A(A),
        .B(B),
        .C(C),
        .D(D),
        .Z(dout_unopt)
    );
    
    always @(s, A, B, C, D) begin
        clocks = clocks + 1;
        if (dout_opt !== dout_unopt) begin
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
        #1000000;
        $display("TIMEOUT");
        $finish();
    end
endmodule