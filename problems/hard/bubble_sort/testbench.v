// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input  logic clk,
    input  logic resetn,
    output logic [2:0] din,
    output logic sortit
);
    integer test_case = 0;
    logic [2:0] test_values [0:7];

    integer clk_count = 0;
    always_ff @(posedge clk) begin
        if (resetn) clk_count <= clk_count + 1;
        else        clk_count <= 0;
    end

    initial begin
        sortit = 0;
        din    = 0;

        wait (resetn);

        test_case = 1;
        repeat(8) @(posedge clk) begin
            din = $random;
            $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
        end
        @(posedge clk) sortit = 1;
        repeat(10) @(posedge clk);

        test_case = 2;
        sortit = 0;
        repeat(8) @(posedge clk) begin
            din = 3'b101;
            $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
        end
        @(posedge clk) sortit = 1;
        repeat(10) @(posedge clk);

        test_case = 3;
        sortit = 0;
        din = 7;
        repeat(8) @(posedge clk) begin
            $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
            din = din - 1;
            if (din == 0) din = 7;
        end
        @(posedge clk) sortit = 1;
        repeat(10) @(posedge clk);

        test_case = 4;
        sortit = 0;
        din = 0;
        repeat(8) @(posedge clk) begin
            $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
            din = din + 1;
        end
        @(posedge clk) sortit = 1;
        repeat(10) @(posedge clk);

        test_case = 5;
        sortit = 0;
        test_values = '{3'b001, 3'b111, 3'b010, 3'b110, 3'b011, 3'b101, 3'b100, 3'b000};
        for (int i = 0; i < 8; i++) begin
            @(posedge clk) begin
                din = test_values[i];
                $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
            end
        end
        @(posedge clk) sortit = 1;
        repeat(10) @(posedge clk);

        test_case = 6;
        sortit = 0;
        for (int i = 0; i < 8; i++) begin
            @(posedge clk) begin
                din = (i % 2 == 0) ? 3'b000 : 3'b111;
                $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
            end
        end
        @(posedge clk) sortit = 1;
        repeat(10) @(posedge clk);

        test_case = 7;
        sortit = 0;
        for (int i = 0; i < 4; i++) begin
            @(posedge clk) begin
                din = i[2:0];
                $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
            end
        end
        @(posedge clk) sortit = 1;
        repeat(5) @(posedge clk);

        test_case = 8;
        sortit = 0;
        for (int i = 0; i < 8; i++) begin
            @(posedge clk) begin
                din = (7 - i) & 3'b111;
                $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
            end
        end
        @(posedge clk) sortit = 1;
        @(posedge clk) sortit = 0;
        @(posedge clk) begin
            din = 3'b111;
            $display("Test Case %0d: Loading extra value: %b", test_case, din);
        end
        @(posedge clk) sortit = 1;
        repeat(10) @(posedge clk);
    end
endmodule


module scoreboard_queues #(
    parameter int WIDTH           = 25,
    parameter int MAX_SKEW_CYCLES  = 20,
    parameter int QDEPTH          = 64
)(
    input  logic             clk,
    input  logic             resetn,

    input  logic             sortit,
    input  logic [WIDTH-1:0] dout_opt,
    input  logic [WIDTH-1:0] dout_unopt,

    output logic [31:0] errors,
    output logic [31:0] match,
    output logic [31:0] opt_events,
    output logic [31:0] unopt_events
);
    int cyc;

    int              q_opt_cyc[$];
    logic [WIDTH-1:0] q_opt_val[$];

    int              q_un_cyc[$];
    logic [WIDTH-1:0] q_un_val[$];

    int  skew_ref;
    bit  skew_ref_valid;

    logic sortit_d;
    logic [WIDTH-1:0] dout_opt_d, dout_unopt_d;

    bit pending_opt, pending_unopt;

    function automatic int iabs(input int x);
        if (x < 0) iabs = -x; else iabs = x;
    endfunction

    function automatic bit is_unknown_vec(input logic [WIDTH-1:0] v);
        return (^v === 1'bx);
    endfunction

    task automatic push_opt(input int c, input logic [WIDTH-1:0] v);
        if (q_opt_cyc.size() < QDEPTH) begin
            q_opt_cyc.push_back(c);
            q_opt_val.push_back(v);
            opt_events <= opt_events + 1;
        end else begin
            errors <= errors + 1;
            $display("ERROR: opt queue overflow at cycle %0d (QDEPTH=%0d)", c, QDEPTH);
        end
    endtask

    task automatic push_un(input int c, input logic [WIDTH-1:0] v);
        if (q_un_cyc.size() < QDEPTH) begin
            q_un_cyc.push_back(c);
            q_un_val.push_back(v);
            unopt_events <= unopt_events + 1;
        end else begin
            errors <= errors + 1;
            $display("ERROR: unopt queue overflow at cycle %0d (QDEPTH=%0d)", c, QDEPTH);
        end
    endtask

    task automatic pop_pair_and_check;
        int co, cu, skew;
        logic [WIDTH-1:0] vo, vu;
        begin
            co = q_opt_cyc.pop_front();
            vo = q_opt_val.pop_front();
            cu = q_un_cyc.pop_front();
            vu = q_un_val.pop_front();

            skew = iabs(co - cu);

            if (skew > MAX_SKEW_CYCLES) begin
                errors <= errors + 1;
                $display("MISMATCH: skew too large | opt_cycle=%0d unopt_cycle=%0d |skew|=%0d > %0d",
                         co, cu, skew, MAX_SKEW_CYCLES);
                $display("          opt_val=%h unopt_val=%h", vo, vu);
                disable pop_pair_and_check;
            end

            if (!skew_ref_valid) begin
                skew_ref       = skew;
                skew_ref_valid = 1'b1;
                $display("INFO: locking skew_ref=%0d (from first paired event)", skew_ref);
            end else if (skew != skew_ref) begin
                errors <= errors + 1;
                $display("MISMATCH: inconsistent skew | opt_cycle=%0d unopt_cycle=%0d |skew|=%0d != skew_ref=%0d",
                            co, cu, skew, skew_ref);
                $display("          opt_val=%h unopt_val=%h", vo, vu);
                disable pop_pair_and_check;
            end

            if (vo !== vu) begin
                errors <= errors + 1;
                $display("MISMATCH: value mismatch | opt_cycle=%0d unopt_cycle=%0d | opt_val=%h unopt_val=%h",
                         co, cu, vo, vu);
            end else begin
                match <= match + 1;
                $display("OK: paired result | opt_cycle=%0d unopt_cycle=%0d |skew|=%0d | val=%h",
                         co, cu, skew, vo);
            end
        end
    endtask

    task automatic age_out_if_missing;
        begin
            if ((q_un_cyc.size() > 0) && (q_opt_cyc.size() == 0)) begin
                int t = q_un_cyc[0];
                if (cyc - t > MAX_SKEW_CYCLES) begin
                    logic [WIDTH-1:0] vdrop;
                    int tdrop;
                    tdrop = q_un_cyc.pop_front();
                    vdrop = q_un_val.pop_front();
                    errors <= errors + 1;
                    $display("MISMATCH: missing OPT event for UNOPT cycle=%0d (waited %0d > %0d), dropped val=%h",
                             tdrop, (cyc - tdrop), MAX_SKEW_CYCLES, vdrop);
                end
            end

            if ((q_opt_cyc.size() > 0) && (q_un_cyc.size() == 0)) begin
                int t = q_opt_cyc[0];
                if (cyc - t > MAX_SKEW_CYCLES) begin
                    logic [WIDTH-1:0] vdrop;
                    int tdrop;
                    tdrop = q_opt_cyc.pop_front();
                    vdrop = q_opt_val.pop_front();
                    errors <= errors + 1;
                    $display("MISMATCH: missing UNOPT event for OPT cycle=%0d (waited %0d > %0d), dropped val=%h",
                             tdrop, (cyc - tdrop), MAX_SKEW_CYCLES, vdrop);
                end
            end
        end
    endtask

    always @(posedge clk) begin
        if (!resetn) begin
            errors       <= 0;
            match      <= 0;
            opt_events   <= 0;
            unopt_events <= 0;

            cyc <= 0;

            sortit_d     <= 1'b0;
            dout_opt_d   <= '0;
            dout_unopt_d <= '0;

            q_opt_cyc.delete(); q_opt_val.delete();
            q_un_cyc.delete();  q_un_val.delete();

            pending_opt   <= 1'b0;
            pending_unopt <= 1'b0;

            skew_ref       <= 0;
            skew_ref_valid <= 1'b0;
        end else begin
            cyc <= cyc + 1;

            sortit_d <= sortit;
            if (sortit && !sortit_d) begin
                pending_opt   <= 1'b1;
                pending_unopt <= 1'b1;
            end

            if (pending_opt && (dout_opt !== dout_opt_d) && !is_unknown_vec(dout_opt)) begin
                push_opt(cyc, dout_opt);
                pending_opt <= 1'b0;
            end

            if (pending_unopt && (dout_unopt !== dout_unopt_d) && !is_unknown_vec(dout_unopt)) begin
                push_un(cyc, dout_unopt);
                pending_unopt <= 1'b0;
            end

            dout_opt_d   <= dout_opt;
            dout_unopt_d <= dout_unopt;

            while ((q_opt_cyc.size() > 0) && (q_un_cyc.size() > 0)) begin
                pop_pair_and_check();
            end

            age_out_if_missing();
        end
    end
endmodule



module tb();

    logic clk = 0;
    logic resetn = 0;
    initial forever #5 clk = ~clk;

    initial begin
        #10 resetn = 1;
    end

    logic [2:0] din;
    logic       sortit;

    logic [24:0] dout_opt, dout_unopt;

    logic [31:0] sb_errors, sb_matches, sb_opt_events, sb_unopt_events;

    integer clocks = 0;
    integer total_cycles = 200;

    stimulus_gen stim_gen (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .sortit(sortit)
    );

    opt_model #(3) opt_model_inst (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .sortit(sortit),
        .dout(dout_opt)
    );

    unopt_model #(3) unopt_model_inst (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .sortit(sortit),
        .dout(dout_unopt)
    );

    scoreboard_queues #(
        .WIDTH(25),
        .MAX_SKEW_CYCLES(20),  
        .QDEPTH(64)
    ) sb (
        .clk(clk),
        .resetn(resetn),
        .sortit(sortit),
        .dout_opt(dout_opt),
        .dout_unopt(dout_unopt),
        .errors(sb_errors),
        .match(sb_matches),
        .opt_events(sb_opt_events),
        .unopt_events(sb_unopt_events)
    );

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);
    end

    always @(posedge clk) begin
        clocks = clocks + 1;
        $display("Time=%0t | Cycle=%0d | resetn=%b | din=%b | sortit=%b | opt=%h | unopt=%h | sb_err=%0d sb_match=%0d opt_ev=%0d un_ev=%0d",
                 $time, clocks, resetn, din, sortit, dout_opt, dout_unopt,
                 sb_errors, sb_matches, sb_opt_events, sb_unopt_events);

        if (clocks >= total_cycles) begin
            $finish;
        end
    end

    initial begin
        #100000
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", sb_errors, sb_unopt_events);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
