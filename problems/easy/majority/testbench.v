// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input clk,
    input resetn,
    output reg a,
    output reg b, 
    output reg c
);
    reg [2:0] test_counter;
    reg [1:0] test_mode; 
    
    initial begin
        test_counter = 0;
        test_mode = 0;
    end
    
    always @(posedge clk) begin
        if (!resetn) begin
            a <= 0;
            b <= 0;
            c <= 0;
            test_counter <= 0;
            test_mode <= 0;
        end else begin
            case (test_mode)
                0: begin
                    {a, b, c} <= test_counter;
                    test_counter <= test_counter + 1;
                    
                    if (test_counter == 3'b111)
                        test_mode <= 1;
                end
                
                1: begin
                    if (test_counter[0]) begin
                        a <= ~a;
                        b <= ~b;
                        c <= ~c;
                    end else if (test_counter[1]) begin
                        b <= ~b;
                    end else begin
                        a <= ~a;
                        c <= ~c;
                    end
                    
                    test_counter <= test_counter + 1;
                    
                    if (test_counter == 3'b111 && test_counter[0] == 1'b1)
                        test_mode <= 2;
                end
                
                2: begin
                    a <= b ^ c;
                    b <= a;
                    c <= b;
                    
                    test_counter <= test_counter + 1;
                end
            endcase
        end
    end
endmodule

module tb();

    reg clk = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;
    initial begin
        #10 resetn = 1;
    end

    wire a, b, c;
    
    wire out_opt, out_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 100;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, a, b, c, out_opt, out_unopt);
    end

    wire expected_out;
    assign expected_out = (a + b + c >= 2) ? 1'b1 : 1'b0;

    wire tb_match;
    assign tb_match = (out_opt === out_unopt) && (out_opt === expected_out);

    stimulus_gen stimulus_gen (
        .clk(clk),
        .resetn(resetn),
        .a(a),
        .b(b),
        .c(c)
    );

    opt_model opt_model (
        .a(a),
        .b(b),
        .c(c),
        .out(out_opt)
    );
    unopt_model unopt_model (
        .a(a),
        .b(b),
        .c(c),
        .out(out_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;
        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end
        $display("Time=%0t | Cycle=%0d | resetn=%b | inputs: a=%b b=%b c=%b | opt_out=%b | unopt_out=%b | expected=%b | match=%b",
                 $time, clocks, resetn,
                 a, b, c,
                 out_opt, out_unopt, expected_out, tb_match);

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %1d out of %1d samples", errors, clocks);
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