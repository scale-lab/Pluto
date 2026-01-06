// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps / 1 ps

module stimulus_gen (
    input clk,
    input rst,
    output reg [7:0] in
);
    initial begin
        in = 0;
    end

    always @(posedge clk) begin
        if (rst)
            in <= 0;
        else 
            in <= $random;
    end
endmodule


module tb();

    reg clk = 0;
    reg rst = 0;
    initial forever #5 clk = ~clk;

    wire [7:0] in;
    wire signed [23:0] out_opt, out_unopt;

    integer errors = 0;
    integer clocks = 0;
    integer total_inputs = 0;
    integer total_cycles = 200;

    localparam WINDOW = 10;
    reg signed [23:0] opt_buf [0:WINDOW-1];
    reg signed [23:0] unopt_buf [0:WINDOW-1];
    integer i;
    reg match_window;

    stimulus_gen stim (
        .clk(clk),
        .rst(rst),
        .in(in)
    );

    opt_model opt_model (
        .clk(clk),
        .rst(rst),
        .in_0(in),
        .out(out_opt)
    );

    unopt_model unopt_model (
        .clk(clk),
        .rst(rst),
        .in_0(in),
        .out(out_unopt)
    );

    initial begin
        rst = 1;
        #20 rst = 0;
    end

    always @(posedge clk) begin
        for (i = 0; i < WINDOW-1; i = i + 1) begin
            opt_buf[i] <= opt_buf[i+1];
            unopt_buf[i] <= unopt_buf[i+1];
        end
        opt_buf[WINDOW-1] <= out_opt;
        unopt_buf[WINDOW-1] <= out_unopt;
    end

    always @(*) begin
        match_window = 0;
        if (out_opt === out_unopt) match_window = 1;
        for (i = 0; i < WINDOW; i = i + 1) begin
            if ((out_opt === unopt_buf[i]) || (out_unopt === opt_buf[i]))
                match_window = 1;
        end
    end

    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!match_window) begin
            $display("MISMATCH at cycle %0d | x = %d | opt_y = %d | unopt_y = %d",
                clocks, in, out_opt, out_unopt);
            errors = errors + 1;
        end else begin
            $display("MATCH at cycle %0d | x = %d | opt_y = %d | unopt_y = %d", clocks, in, out_opt, out_unopt);
        end

        total_inputs = total_inputs + 1;

        if (total_inputs >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %1d out of %1d samples", errors, total_inputs);
            $display("Simulation finished at %0d ps", $time);
            $finish;
        end
    end

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst, in, out_opt, out_unopt);
    end

    initial begin
        #1000000
        $display("TIMEOUT");
        $finish;
    end

endmodule
