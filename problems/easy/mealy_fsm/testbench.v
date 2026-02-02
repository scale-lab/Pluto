// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input  clk,
    output reg resetn,
    output reg din,
    output reg cen
);
    localparam int PATTERN_LEN = 30;
    reg [1:0] test_patterns [0:PATTERN_LEN-1];
    integer pattern_index;

    int rst_cnt;

    initial begin
        test_patterns[0]  = 2'b00;
        test_patterns[1]  = 2'b00;
        test_patterns[2]  = 2'b00;
        test_patterns[3]  = 2'b01;
        test_patterns[4]  = 2'b01;
        test_patterns[5]  = 2'b01;
        test_patterns[6]  = 2'b10;
        test_patterns[7]  = 2'b11;
        test_patterns[8]  = 2'b11;
        test_patterns[9]  = 2'b11;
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
        rst_cnt = 0;
    end

    always @(posedge clk) begin
        if (!resetn) begin
            rst_cnt <= rst_cnt + 1;
            if (rst_cnt >= 2) resetn <= 1'b1;
            {din, cen} <= 2'b00;
        end else begin
            if (pattern_index < PATTERN_LEN) begin
                {din, cen} <= test_patterns[pattern_index];
                pattern_index <= pattern_index + 1;
            end else begin
                {din, cen} <= {$random, $random};
            end
        end
    end
endmodule


module scoreboard_xy #(
    parameter int MAX_SKEW_CYCLES = 1,
    parameter int QDEPTH          = 64
)(
    input  logic clk,
    input  logic resetn,

    input  logic doutx_opt,
    input  logic douty_opt,
    input  logic doutx_unopt,
    input  logic douty_unopt,

    output logic        match_done,   
    output logic [31:0] errors,
    output logic [31:0] match,
    output logic [31:0] opt_events,
    output logic [31:0] unopt_events
);
    int cyc;

    int        q_opt_cyc[$];
    logic [1:0] q_opt_val[$];

    int        q_un_cyc[$];
    logic [1:0] q_un_val[$];

    logic [1:0] opt_prev, un_prev;

    int skew_ref;
    bit skew_ref_valid;

    function automatic int iabs(input int x);
        if (x < 0) iabs = -x;
        else       iabs = x;
    endfunction

    function automatic bit is_known2(input logic [1:0] v);
        is_known2 = (^v !== 1'bx);
    endfunction

    task automatic push_opt(input int c, input logic [1:0] v);
        if (q_opt_cyc.size() < QDEPTH) begin
            q_opt_cyc.push_back(c);
            q_opt_val.push_back(v);
            opt_events++;
        end else begin
            $display("ERROR: opt event queue overflow at cycle %0d (QDEPTH=%0d)", c, QDEPTH);
            errors++;
        end
    endtask

    task automatic push_un(input int c, input logic [1:0] v);
        if (q_un_cyc.size() < QDEPTH) begin
            q_un_cyc.push_back(c);
            q_un_val.push_back(v);
            unopt_events++;
        end else begin
            $display("ERROR: unopt event queue overflow at cycle %0d (QDEPTH=%0d)", c, QDEPTH);
            errors++;
        end
    endtask

    task automatic pop_pair_and_check;
        int        c_opt, c_un, skew;
        logic [1:0] v_opt, v_un;
        begin
            c_opt = q_opt_cyc.pop_front();
            v_opt = q_opt_val.pop_front();
            c_un  = q_un_cyc.pop_front();
            v_un  = q_un_val.pop_front();

            match_done <= 1'b1; 

            skew = iabs(c_opt - c_un);

            if (skew > MAX_SKEW_CYCLES) begin
                errors++;
                $display("MISMATCH: skew too large | opt_cycle=%0d unopt_cycle=%0d |skew|=%0d > %0d",
                         c_opt, c_un, skew, MAX_SKEW_CYCLES);
            end else if (v_opt !== v_un) begin
                errors++;
                $display("MISMATCH: value differs | opt_cycle=%0d opt_val=%b | unopt_cycle=%0d unopt_val=%b",
                         c_opt, v_opt, c_un, v_un);
            end else begin
                if (!skew_ref_valid) begin
                    skew_ref       = skew;
                    skew_ref_valid = 1'b1;
                    $display("INFO: locking global skew_ref=%0d (from first valid pair)", skew_ref);
                end else if (skew != skew_ref) begin
                    errors++;
                    $display("MISMATCH: inconsistent skew | opt_cycle=%0d unopt_cycle=%0d |skew|=%0d != skew_ref=%0d",
                             c_opt, c_un, skew, skew_ref);
                end else begin
                    match++;
                    $display("OK: paired event | opt_cycle=%0d unopt_cycle=%0d val=%b |skew|=%0d",
                             c_opt, c_un, v_opt, skew);
                end
            end
        end
    endtask
    
    logic [1:0] opt_cur, un_cur;

    always @(posedge clk) begin
        match_done <= 1'b0;

        if (!resetn) begin
            errors       <= 32'd0;
            match      <= 32'd0;
            opt_events   <= 32'd0;
            unopt_events <= 32'd0;
            cyc          <= 0;

            q_opt_cyc.delete();
            q_opt_val.delete();
            q_un_cyc.delete();
            q_un_val.delete();

            opt_prev <= 2'b00;
            un_prev  <= 2'b00;

            skew_ref       <= 0;
            skew_ref_valid <= 1'b0;
        end else begin
            cyc <= cyc + 1;

            opt_cur = {doutx_opt,  douty_opt};
            un_cur  = {doutx_unopt, douty_unopt};

            if (is_known2(opt_cur) && is_known2(opt_prev) && (opt_cur != opt_prev))
                push_opt(cyc, opt_cur);

            if (is_known2(un_cur) && is_known2(un_prev) && (un_cur != un_prev))
                push_un(cyc, un_cur);

            opt_prev <= opt_cur;
            un_prev  <= un_cur;

            while ((q_opt_cyc.size() > 0) && (q_un_cyc.size() > 0)) begin
                pop_pair_and_check();
            end

            if ((q_un_cyc.size() > 0) && (q_opt_cyc.size() == 0)) begin
                int t;
                t = q_un_cyc[0];
                if (cyc - t > MAX_SKEW_CYCLES) begin
                    void'(q_un_cyc.pop_front());
                    void'(q_un_val.pop_front());
                    errors++;
                    match_done <= 1'b1;
                    $display("MISMATCH: missing OPT event for UNOPT cycle=%0d (waited %0d cycles > %0d)",
                             t, (cyc - t), MAX_SKEW_CYCLES);
                end
            end

            if ((q_opt_cyc.size() > 0) && (q_un_cyc.size() == 0)) begin
                int t;
                t = q_opt_cyc[0];
                if (cyc - t > MAX_SKEW_CYCLES) begin
                    void'(q_opt_cyc.pop_front());
                    void'(q_opt_val.pop_front());
                    errors++;
                    match_done <= 1'b1;
                    $display("MISMATCH: missing UNOPT event for OPT cycle=%0d (waited %0d cycles > %0d)",
                             t, (cyc - t), MAX_SKEW_CYCLES);
                end
            end
        end
    end
endmodule


module tb();
    reg clk = 0;
    wire resetn;
    wire din, cen;

    initial forever #5 clk = ~clk;

    wire doutx_opt,  douty_opt;
    wire doutx_unopt, douty_unopt;

    wire        sb_match_done;
    wire [31:0] sb_errors, sb_matches, sb_opt_events, sb_unopt_events;

    integer clocks = 0;
    integer total_cycles = 200;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);
    end

    stimulus_gen stimulus (
        .clk(clk),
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

    scoreboard_xy #(
        .MAX_SKEW_CYCLES(1),
        .QDEPTH(64)
    ) sb (
        .clk(clk),
        .resetn(resetn),
        .doutx_opt(doutx_opt),
        .douty_opt(douty_opt),
        .doutx_unopt(doutx_unopt),
        .douty_unopt(douty_unopt),
        .match_done(sb_match_done),
        .errors(sb_errors),
        .match(sb_matches),
        .opt_events(sb_opt_events),
        .unopt_events(sb_unopt_events)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;

        $display("Time=%0t | Cycle=%0d | resetn=%b | din=%b | cen=%b | opt={%b%b} unopt={%b%b} | sb_err=%0d sb_match=%0d opt_ev=%0d un_ev=%0d mdone=%b",
                 $time, clocks, resetn, din, cen,
                 doutx_opt, douty_opt, doutx_unopt, douty_unopt,
                 sb_errors, sb_matches, sb_opt_events, sb_unopt_events, sb_match_done);

        if (clocks >= total_cycles) begin
            $finish;
        end
    end

    initial begin
        #1000000;
        $display("TIMEOUT");
        $finish;
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", sb_errors, sb_unopt_events);
        $display("Simulation finished at %0d ps", $time);
    end
endmodule
