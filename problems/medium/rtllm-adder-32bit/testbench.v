// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps 

module stimulus_gen_32 (
    input  wire        clk,
    output reg  [32:1] A,
    output reg  [32:1] B
);
    initial begin
        A = {32{1'b0}};
        B = {32{1'b0}};
    end

    always @(posedge clk) begin
        A <= $random;
        B <= $random;
    end
endmodule

module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk;
    wire [32:1] A, B;
    wire [32:1] S_dut;
    wire        C32_dut;

    reg  [32:1] S_ref;
    reg         C32_ref;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, A, B, S_dut, C32_dut, S_ref, C32_ref);
    end

    stimulus_gen_32 stim1 (
        .clk (clk),
        .A   (A),
        .B   (B)
    );

    opt_model dut_opt (
        .A  (A),
        .B  (B),
        .S  (S_dut),
        .C32(C32_dut)
    );

    always @* begin
        {C32_ref, S_ref} = A + B; 
    end

    wire tb_match = ({C32_dut, S_dut} === {C32_ref, S_ref});

    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
            $display("MISMATCH @ Time=%0t | Cycle=%0d", $time, clocks);
            $display(" A=%032b  B=%032b", A, B);
            $display(" DUT:  C32=%b  S=%032b", C32_dut, S_dut);
            $display(" REF:  C32=%b  S=%032b", C32_ref, S_ref);
            $display("------------------------------");
        end else begin
            $display("Time=%0t | Cycle=%0d | A=%08h B=%08h | DUT={C32=%b,S=%08h} | match=1",
                     $time, clocks, A, B, C32_dut, S_dut);
        end

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %0d out of %0d samples", errors, clocks);
            $display("First error time: %0d ps", errortime);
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
