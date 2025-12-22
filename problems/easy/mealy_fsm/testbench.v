// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input clk,
    input match_done,   
    output reg resetn,
    output reg din,
    output reg cen
);
    localparam PATTERN_LEN = 30;
    reg [1:0] test_patterns [0:PATTERN_LEN-1];
    integer pattern_index;

    reg wait_for_match;

    initial begin
        test_patterns[0] = 2'b00;
        test_patterns[1] = 2'b00;
        test_patterns[2] = 2'b00;
        test_patterns[3] = 2'b01;
        test_patterns[4] = 2'b01;
        test_patterns[5] = 2'b01;
        test_patterns[6] = 2'b10;
        test_patterns[7] = 2'b11;
        test_patterns[8] = 2'b11;
        test_patterns[9] = 2'b11;
        test_patterns[10] = 2'b01;
        test_patterns[11] = 2'b11;
        test_patterns[12] = 2'b01;
        test_patterns[13] = 2'b11;
        test_patterns[14] = 2'b00;
        test_patterns[15] = 2'b01;
        test_patterns[16] = 2'b00;
        test_patterns[17] = 2'b01;
        test_patterns[18] = 2'b01;
        test_patterns[19] = 2'b11;
        test_patterns[20] = 2'b11;
        test_patterns[21] = 2'b01;
        test_patterns[22] = 2'b11;
        test_patterns[23] = 2'b01;
        test_patterns[24] = 2'b01;
        test_patterns[25] = 2'b11;
        test_patterns[26] = 2'b01;
        test_patterns[27] = 2'b00;
        test_patterns[28] = 2'b01;
        test_patterns[29] = 2'b00;

        din = 0;
        cen = 0;
        resetn = 0;
        pattern_index = 0;
        wait_for_match = 0;
    end

    always @(posedge clk) begin
        if (pattern_index == 2) begin
            resetn <= 1;  
        end

        if (wait_for_match) begin
            if (match_done) begin
                wait_for_match <= 0; 
            end
        end else begin
            if (pattern_index < PATTERN_LEN) begin
                {din, cen} <= test_patterns[pattern_index];
                pattern_index <= pattern_index + 1;
                wait_for_match <= 1;
            end else begin
                {din, cen} <= {$random, $random};
                wait_for_match <= 1;
            end
        end
    end
endmodule

module tb();
    reg clk = 0;
    wire resetn;
    wire din, cen;

    initial forever #5 clk = ~clk;

    wire doutx_opt, douty_opt;
    wire doutx_unopt, douty_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, doutx_opt, douty_opt, doutx_unopt, douty_unopt);
    end

    localparam WINDOW = 10;
    reg [WINDOW-1:0] doutx_opt_buf, douty_opt_buf;
    reg [WINDOW-1:0] doutx_unopt_buf, douty_unopt_buf;
    integer i;

    reg tb_match_window;

    always @(*) begin
        tb_match_window = 0;

        if ((doutx_opt === doutx_unopt) && (douty_opt === douty_unopt))
            tb_match_window = 1;

        for (i = 0; i < WINDOW; i = i + 1) begin
            if ((doutx_opt === doutx_unopt_buf[i]) && (douty_opt === douty_unopt_buf[i]))
                tb_match_window = 1;
            if ((doutx_unopt === doutx_opt_buf[i]) && (douty_unopt === douty_opt_buf[i]))
                tb_match_window = 1;
        end
    end

    always @(posedge clk) begin
        doutx_opt_buf <= {doutx_opt_buf[WINDOW-2:0], doutx_opt};
        douty_opt_buf <= {douty_opt_buf[WINDOW-2:0], douty_opt};
        doutx_unopt_buf <= {doutx_unopt_buf[WINDOW-2:0], doutx_unopt};
        douty_unopt_buf <= {douty_unopt_buf[WINDOW-2:0], douty_unopt};
    end

    stimulus_gen stimulus (
        .clk(clk),
        .match_done(tb_match_window),
        .resetn(resetn),
        .din(din),
        .cen(cen)
    );

    opt_model opt_model (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .cen(cen),
        .doutx(doutx_opt),
        .douty(douty_opt)
    );

    unopt_model unopt_model (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .cen(cen),
        .doutx(doutx_unopt),
        .douty(douty_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;
        #1;
        if (!tb_match_window) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | resetn=%b | din=%b | cen=%b | opt_x=%b opt_y=%b | unopt_x=%b unopt_y=%b | match=%b",
         $time, clocks, resetn, din, cen,
         doutx_opt, douty_opt,
         doutx_unopt, douty_unopt,
         tb_match_window);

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
