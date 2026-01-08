// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns / 1ps

module stimulus_gen (
    input clk,
    input resetn,
    output reg s,
    output reg [31:0] A,
    output reg [31:0] B,
    output reg [31:0] C,
    output reg [31:0] D
);
    initial begin
        s = 0;
        A = 0;
        B = 0;
        C = 0;
        D = 0;
    end

    always @(posedge clk) begin
        if (!resetn) begin
            s <= 0;
            A <= 0;
            B <= 0;
            C <= 0;
            D <= 0;
        end
        else begin
            s <= $random;
            A <= $random;
            B <= $random;
            C <= $random;
            D <= $random;
        end
    end
endmodule

module tb();
    reg clk = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;
    
    wire s;
    wire [31:0] A, B, C, D;
    wire [32:0] dout_opt, dout_unopt;
    
    integer errors = 0;
    integer clocks = 0;
    integer total_cycles = 200;
    
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, s, A, B, C, D, dout_opt, dout_unopt);
    end
    
    wire tb_match = (dout_opt === dout_unopt);
    
    stimulus_gen stim (
        .clk(clk),
        .resetn(resetn),
        .s(s),
        .A(A),
        .B(B),
        .C(C),
        .D(D)
    );
    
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
    
    initial begin
        resetn = 0;
        #20 resetn = 1;
    end
    
    always @(posedge clk) begin
        clocks = clocks + 1;
        
        if (!tb_match) begin
            errors = errors + 1;
        end
        
        $display("Time=%0t | Cycle=%0d | s=%b | A=%h | B=%h | C=%h | D=%h | opt=%h | unopt=%h | match=%b |",
            $time, clocks, s, A, B, C, D, dout_opt, dout_unopt, tb_match);
        
        if (clocks >= total_cycles) begin
            $finish;
        end
    end
    
    initial begin
        #1000000;
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule