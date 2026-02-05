// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen #(
    parameter integer HOLD_CYCLES = 10
)(
    input  wire       clk,
    input  wire       resetn,
    output reg        vec_fire,

    output reg        LOAD,
    output reg [2:0]  LOAD_VAL,
    output reg        UP_DOWN,
    output reg        CARRY_IN
);
    integer hold_cnt;

    initial begin
        LOAD     = 1'b0;
        LOAD_VAL = 3'b000;
        UP_DOWN  = 1'b0;
        CARRY_IN = 1'b0;
        hold_cnt = 0;
        vec_fire = 0;
    end

    always @(posedge clk) begin
        if (!resetn) begin
            LOAD     <= 1'b0;
            LOAD_VAL <= 3'b000;
            UP_DOWN  <= 1'b0;
            CARRY_IN <= 1'b0;
            hold_cnt <= 0;
            vec_fire <= 1'b0;
        end else begin
            vec_fire <= 1'b0;
            if (hold_cnt == 0) begin
                LOAD     <= (($random % 4) == 0);
                LOAD_VAL <= $random;
                UP_DOWN  <= $random;
                CARRY_IN <= $random;

                vec_fire <= 1'b1;          
                hold_cnt <= HOLD_CYCLES-1;
            end else begin
                hold_cnt <= hold_cnt - 1;
            end
        end
    end
endmodule

module scoreboard #(
    parameter int MAX_SKEW_CYCLES = 10,
    parameter int QDEPTH          = 256,
    parameter int WIDTH           = 3
)(
    input  logic             clk,
    input  logic             resetn,

    input  logic [WIDTH-1:0] dout_opt,
    input  logic [WIDTH-1:0] dout_unopt,

    output logic [31:0]      errors,
    output logic [31:0]      match,
    output logic [31:0]      opt_events,
    output logic [31:0]      unopt_events
);
    int cyc;

    int q_opt_cyc[$];
    int q_un_cyc[$];
    int q_opt_val[$];
    int q_un_val[$];

    logic [WIDTH-1:0] opt_d, un_d;
    logic opt_event, un_event;

    int c_opt, c_un, skew_abs;
    int v_opt, v_un;

    int  skew_ref_signed;
    bit  skew_locked;

    function automatic int iabs(input int x);
        if (x < 0) iabs = -x;
        else       iabs = x;
    endfunction

    function automatic bit known_vec(input logic [WIDTH-1:0] v);
        if ((^v === 1'bx)) known_vec = 1'b0;
        else               known_vec = 1'b1;
    endfunction

    task automatic push_opt(input int c, input int v);
        if (q_opt_cyc.size() < QDEPTH) begin
            q_opt_cyc.push_back(c);
            q_opt_val.push_back(v);
            opt_events++;
        end else begin
            $display("ERROR: opt queue overflow at cycle %0d (QDEPTH=%0d)", c, QDEPTH);
            errors++;
        end
    endtask

    task automatic push_unopt(input int c, input int v);
        if (q_un_cyc.size() < QDEPTH) begin
            q_un_cyc.push_back(c);
            q_un_val.push_back(v);
            unopt_events++;
        end else begin
            $display("ERROR: unopt queue overflow at cycle %0d (QDEPTH=%0d)", c, QDEPTH);
            errors++;
        end
    endtask

    task automatic pop_pair_and_check;
        int skew_signed;
        begin
            c_opt = q_opt_cyc.pop_front();
            v_opt = q_opt_val.pop_front();
            c_un  = q_un_cyc.pop_front();
            v_un  = q_un_val.pop_front();

            skew_signed = c_un - c_opt;     
            skew_abs    = iabs(skew_signed);

            if (skew_abs > MAX_SKEW_CYCLES) begin
                errors++;
                $display("MISMATCH: skew too large | opt(cyc=%0d,val=%0b) unopt(cyc=%0d,val=%0b) skew=%0d > %0d",
                         c_opt, v_opt[WIDTH-1:0], c_un, v_un[WIDTH-1:0], skew_abs, MAX_SKEW_CYCLES);
                return;
            end

            if (!skew_locked) begin
                skew_locked     = 1'b1;
                skew_ref_signed = skew_signed;
                $display("LOCK: skew_ref_signed=%0d using VALUE match opt(cyc=%0d,val=%0b) unopt(cyc=%0d,val=%0b)",
                         skew_ref_signed, c_opt, v_opt[WIDTH-1:0], c_un, v_un[WIDTH-1:0]);
            end else begin
                if (skew_signed !== skew_ref_signed) begin
                    errors++;
                    $display("MISMATCH: inconsistent skew | opt(cyc=%0d,val=%0b) unopt(cyc=%0d,val=%0b) skew=%0d != skew_ref=%0d",
                             c_opt, v_opt[WIDTH-1:0], c_un, v_un[WIDTH-1:0], skew_signed, skew_ref_signed);
                    return;
                end
            end

            if (v_opt !== v_un) begin
                errors++;
                $display("MISMATCH: value | opt(cyc=%0d,val=%0b) unopt(cyc=%0d,val=%0b) skew_ref=%0d",
                         c_opt, v_opt[WIDTH-1:0], c_un, v_un[WIDTH-1:0], skew_ref_signed);
            end else begin
                match++;
                $display("OK: opt(cyc=%0d,val=%0b) unopt(cyc=%0d,val=%0b) skew_ref=%0d",
                         c_opt, v_opt[WIDTH-1:0], c_un, v_un[WIDTH-1:0], skew_ref_signed);
            end
        end
    endtask

    always @(posedge clk) begin
        if (!resetn) begin
            errors       <= 32'd0;
            match        <= 32'd0;
            opt_events   <= 32'd0;
            unopt_events <= 32'd0;
            cyc          <= 0;

            opt_d        <= '0;
            un_d         <= '0;
            opt_event    <= 1'b0;
            un_event     <= 1'b0;

            skew_locked  <= 1'b0;
            skew_ref_signed <= 0;

            q_opt_cyc.delete(); q_opt_val.delete();
            q_un_cyc.delete();  q_un_val.delete();
        end else begin
            cyc <= cyc + 1;

            opt_event <= (known_vec(dout_opt) && known_vec(opt_d) && (dout_opt !== opt_d));
            un_event  <= (known_vec(dout_unopt) && known_vec(un_d) && (dout_unopt !== un_d));

            opt_d <= dout_opt;
            un_d  <= dout_unopt;

            if (opt_event)   push_opt(cyc, dout_opt);
            if (un_event)    push_unopt(cyc, dout_unopt);

            while ((q_opt_cyc.size() > 0) && (q_un_cyc.size() > 0)) begin
                pop_pair_and_check();
            end

            if ((q_un_cyc.size() > 0) && (q_opt_cyc.size() == 0)) begin
                int t, dropped_c, dropped_v;
                t = q_un_cyc[0];
                if (cyc - t > MAX_SKEW_CYCLES) begin
                    dropped_c = q_un_cyc.pop_front();
                    dropped_v = q_un_val.pop_front();
                    errors  <= errors + 1;
                    $display("MISMATCH: missing OPT event for UNOPT head (cyc=%0d,val=%0b) waited %0d > %0d",
                             dropped_c, dropped_v[WIDTH-1:0], (cyc - t), MAX_SKEW_CYCLES);
                end
            end

            if ((q_opt_cyc.size() > 0) && (q_un_cyc.size() == 0)) begin
                int t, dropped_c, dropped_v;
                t = q_opt_cyc[0];
                if (cyc - t > MAX_SKEW_CYCLES) begin
                    dropped_c = q_opt_cyc.pop_front();
                    dropped_v = q_opt_val.pop_front();
                    errors  <= errors + 1;
                    $display("MISMATCH: missing UNOPT event for OPT head (cyc=%0d,val=%0b) waited %0d > %0d",
                             dropped_c, dropped_v[WIDTH-1:0], (cyc - t), MAX_SKEW_CYCLES);
                end
            end
        end
    end
endmodule



module tb_counter;
    logic clk = 1'b0;
    always #5 clk = ~clk;

    logic resetn = 1'b0;
    initial begin
        resetn = 1'b0;
        #30 resetn = 1'b1;
    end

    localparam int TOTAL_CYCLES    = 200;
    localparam int MAX_SKEW_CYCLES = 10;

    logic       LOAD;
    logic [2:0] LOAD_VAL;
    logic       UP_DOWN;
    logic       CARRY_IN;

    logic [2:0] Q_opt, Q_ref;
    logic       done_opt, done_ref;

    logic [31:0] sb_errors, sb_matches, sb_opt_events, sb_unopt_events;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_counter);
    end

    wire vec_fire;

    stimulus_gen #(
        .HOLD_CYCLES(MAX_SKEW_CYCLES)
    ) stim (
        .clk(clk),
        .resetn(resetn),
        .vec_fire(vec_fire),
        .LOAD(LOAD),
        .LOAD_VAL(LOAD_VAL),
        .UP_DOWN(UP_DOWN),
        .CARRY_IN(CARRY_IN)
    );

    scoreboard #(
        .MAX_SKEW_CYCLES(MAX_SKEW_CYCLES),
        .QDEPTH(256),
        .WIDTH(3)
    ) sb (
        .clk(clk),
        .resetn(resetn),
        .dout_opt(Q_opt),
        .dout_unopt(Q_ref),
        .errors(sb_errors),
        .match(sb_matches),
        .opt_events(sb_opt_events),
        .unopt_events(sb_unopt_events)
    );

    opt_model uut_opt (
        .CLK      (clk),
        .RST_N    (resetn),
        .LOAD     (LOAD),
        .LOAD_VAL (LOAD_VAL),
        .UP_DOWN  (UP_DOWN),
        .CARRY_IN (CARRY_IN),
        .Q        (Q_opt)
    );

    unopt_model uut_ref (
        .CLK      (clk),
        .RST_N    (resetn),
        .LOAD     (LOAD),
        .LOAD_VAL (LOAD_VAL),
        .UP_DOWN  (UP_DOWN),
        .CARRY_IN (CARRY_IN),
        .Q        (Q_ref)
    );

    int clocks = 0;
    always @(posedge clk) begin
        clocks <= clocks + 1;

        $display("Time=%0t | Cycle=%0d | resetn=%b | LOAD=%b LOAD_VAL=%0h UP_DOWN=%b CARRY_IN=%b | opt=%0b done_o=%b | ref=%0b done_r=%b | sb_err=%0d sb_match=%0d opt_ev=%0d un_ev=%0d",
                 $time, clocks, resetn, LOAD, LOAD_VAL, UP_DOWN, CARRY_IN,
                 Q_opt, done_opt, Q_ref, done_ref,
                 sb_errors, sb_matches, sb_opt_events, sb_unopt_events);

        if (clocks >= TOTAL_CYCLES) $finish;
    end

    initial begin
        #1000000
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d (events checked=%0d)", sb_errors, sb_matches + sb_errors);
        $display("opt_events=%0d unopt_events=%0d", sb_opt_events, sb_unopt_events);
        $display("Simulation finished at %0t ps", $time);
    end
endmodule
