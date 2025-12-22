// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input clk,
    input match_done,
    output reg rst_n,
    output reg [7:0] din
);
    integer i;
    reg [7:0] test_patterns [0:49];
    integer pattern_index = 0;
    reg wait_for_match = 0;

    initial begin
        rst_n = 0;
        #20;
        rst_n = 1;
    end

    initial begin
        test_patterns[0] = 8'h00;
        test_patterns[1] = 8'h01;
        test_patterns[2] = 8'h03;
        test_patterns[3] = 8'h55;
        test_patterns[4] = 8'hAA;
        test_patterns[5] = 8'hFF;
        test_patterns[6] = 8'h80;
        test_patterns[7] = 8'h7F;
        test_patterns[8] = 8'hF0;
        test_patterns[9] = 8'h0F;
        for (i = 0; i < 8; i = i + 1)
            test_patterns[10 + i] = (1 << i);
        test_patterns[18] = 8'h33;
        test_patterns[19] = 8'h35;
        test_patterns[20] = 8'hA5;
        test_patterns[21] = 8'h87;
        test_patterns[22] = 8'h96;
        for (i = 23; i < 50; i = i + 1)
            test_patterns[i] = $random;
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            din <= 8'h00;
            pattern_index <= 0;
            wait_for_match <= 0;
        end else if (!wait_for_match) begin
            if (pattern_index < 50) begin
                din <= test_patterns[pattern_index];
                wait_for_match <= 1;
            end else begin
                din <= $random;
                wait_for_match <= 1;
            end
        end else if (match_done) begin
            pattern_index <= pattern_index + 1;
            wait_for_match <= 0;
        end
    end
endmodule

module tb();
    reg [7:0] din;
    wire rst_n;
    reg clk = 0;
    initial forever #5 clk = ~clk;

    wire dout_opt, dout_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("parity_8bit_wave.vcd");
        $dumpvars(1, din, dout_opt, dout_unopt);
        $display("Time | Input | Tree | Area | Match");
        $display("------------------------------");
    end

    localparam WINDOW = 10;
    reg [WINDOW-1:0] tree_buf, area_buf;
    integer i;
    reg tb_match_window;

    always @(posedge clk) begin
        tree_buf <= {tree_buf[WINDOW-2:0], dout_opt};
        area_buf <= {area_buf[WINDOW-2:0], dout_unopt};
    end

    always @(*) begin
        tb_match_window = 0;
        if (dout_opt === dout_unopt) tb_match_window = 1;
        for (i = 0; i < WINDOW; i = i + 1) begin
            if ((dout_opt === area_buf[i]) || (dout_unopt === tree_buf[i]))
                tb_match_window = 1;
        end
    end

    stimulus_gen stimulus (
        .clk(clk),
        .match_done(tb_match_window),
        .din(din),
        .rst_n(rst_n)
    );

    opt_model parity_tree (
        .in(din),
        .clk(clk),
        .out(dout_opt)
    );

    unopt_model parity_area (
        .in(din),
        .clk(clk),
        .out(dout_unopt)
    );

    always @(posedge clk) begin
        #1;
        clocks = clocks + 1;
        
        $display("%0t | %h | %b | %b | %b", 
            $time, din, dout_opt, dout_unopt, tb_match_window);
        
        if (!tb_match_window) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
            $display("MISMATCH: din = %h, opt = %b, unopt = %b", din, dout_opt, dout_unopt);
        end

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %1d out of %1d samples", errors, clocks);
            $display("First error at: %0d ps (if any)", errortime);
            $display("Simulation finished at %0d ps", $time);
            $finish;
        end
    end

    initial begin
        #200000000
        $display("TIMEOUT");
        $finish();
    end
endmodule

