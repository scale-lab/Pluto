// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input clk,
    input resetn,
    output reg [7:0] din,
    output reg [2:0] addr,
    output reg wr,
    output reg rd
);

    initial begin
        din = 0;
        addr = 0;
        wr = 0;
        rd = 0;
    end

    always @(posedge clk) begin
        din <= $random;
        addr <= $random % 8;
        wr <= $random % 2;
        rd <= $random % 2;
    end

endmodule

module tb();

    reg clk = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;

    wire [7:0] din, dout_opt, dout_unopt;
    wire [2:0] addr;
    wire wr, rd;
    wire error_opt, error_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, din, addr, wr, rd, dout_opt, error_opt, dout_unopt, error_unopt);
    end

    wire tb_match;
    assign tb_match = (dout_opt === dout_unopt) && (error_opt === error_unopt);

    stimulus_gen stim1 (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .addr(addr),
        .wr(wr),
        .rd(rd)
    );

    opt_model opt_model (
        .din(din),
        .addr(addr),
        .wr(wr),
        .rd(rd),
        .clk(clk),
        .resetn(resetn),
        .dout(dout_opt),
        .error(error_opt)
    );

    unopt_model unopt_model (
        .din(din),
        .addr(addr),
        .wr(wr),
        .rd(rd),
        .clk(clk),
        .resetn(resetn),
        .dout(dout_unopt),
        .error(error_unopt)
    );

    initial begin
        resetn = 0;
        #20 resetn = 1; 
    end

    always @(posedge clk) begin
        clocks = clocks + 1;
        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | resetn=%b | din=%h | addr=%0d | wr=%b | rd=%b | opt_out=%h err=%b | unopt_out=%h err=%b | match=%b",
            $time, clocks, resetn, din, addr, wr, rd,
            dout_opt, error_opt,
            dout_unopt, error_unopt,
            tb_match);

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