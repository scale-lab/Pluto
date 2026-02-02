// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns/1ps

module stimulus_gen (
    input  wire clk,
    output reg  data_in,
    output reg  rst_n
);
    reg [3:0] counter;

    initial begin
        counter = 0;
        data_in = 0;
        rst_n   = 1'b0;
        #20 rst_n = 1'b1;
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            counter <= 0;
            data_in <= 0;
        end else begin
            counter <= counter + 1;

            case (counter)
                4'd3: data_in <= 1;   
                4'd4: data_in <= 0;   
                4'd5: data_in <= 0;   
                4'd6: data_in <= 1;   
                default: data_in <= $random & 1;
            endcase
        end
    end
endmodule


module scoreboard #(
    parameter int MAX_SKEW_CYCLES = 1,
    parameter int QDEPTH          = 64
)(
    input  logic clk,
    input  logic resetn,

    input  logic dout_opt,
    input  logic dout_unopt,

    output logic [31:0] errors,
    output logic [31:0] match,
    output logic [31:0] opt_events,
    output logic [31:0] unopt_events
);
    int cyc;

    int q_opt[$];
    int q_unopt[$];

    logic dout_opt_d, dout_unopt_d;

    int skew_ref;
    bit skew_ref_valid;

    function automatic int iabs(input int x);
        return (x < 0) ? -x : x;
    endfunction

    wire opt_event_now   = (dout_opt   === 1'b1) && (dout_opt_d   === 1'b0);
    wire unopt_event_now = (dout_unopt === 1'b1) && (dout_unopt_d === 1'b0);

    int popped_opt, popped_unopt;

    task automatic push_opt(input int c);
        if (q_opt.size() < QDEPTH) begin
            q_opt.push_back(c);
            opt_events <= opt_events + 1;
        end else begin
            $display("ERROR: opt queue overflow at cycle %0d", c);
            errors <= errors + 1;
        end
    endtask

    task automatic push_unopt(input int c);
        if (q_unopt.size() < QDEPTH) begin
            q_unopt.push_back(c);
            unopt_events <= unopt_events + 1;
        end else begin
            $display("ERROR: unopt queue overflow at cycle %0d", c);
            errors <= errors + 1;
        end
    endtask

    always @(posedge clk) begin
        if (!resetn) begin
            errors       <= 0;
            match        <= 0;
            opt_events   <= 0;
            unopt_events <= 0;
            cyc          <= 0;

            dout_opt_d   <= 1'b0;
            dout_unopt_d <= 1'b0;

            q_opt.delete();
            q_unopt.delete();

            skew_ref       <= 0;
            skew_ref_valid <= 1'b0;

        end else begin
            cyc <= cyc + 1;

            dout_opt_d   <= dout_opt;
            dout_unopt_d <= dout_unopt;

            if (opt_event_now)   push_opt(cyc);
            if (unopt_event_now) push_unopt(cyc);

            while ((q_opt.size() > 0) && (q_unopt.size() > 0)) begin
                int c_opt, c_un, skew;

                popped_opt   = q_opt.pop_front();
                popped_unopt = q_unopt.pop_front();
                c_opt = popped_opt;
                c_un  = popped_unopt;

                skew = iabs(c_opt - c_un);

                if (skew > MAX_SKEW_CYCLES) begin
                    errors <= errors + 1;
                    $display("MISMATCH: skew too large | opt_cycle=%0d unopt_cycle=%0d |skew|=%0d > %0d",
                             c_opt, c_un, skew, MAX_SKEW_CYCLES);
                end else begin
                    if (!skew_ref_valid) begin
                        skew_ref       <= skew;
                        skew_ref_valid <= 1'b1;
                        $display("INFO: locking global skew_ref=%0d", skew);
                    end else if (skew != skew_ref) begin
                        errors <= errors + 1;
                        $display("MISMATCH: inconsistent skew | opt_cycle=%0d unopt_cycle=%0d |skew|=%0d != %0d",
                                 c_opt, c_un, skew, skew_ref);
                    end else begin
                        match <= match + 1;
                        $display("OK: paired detection | opt_cycle=%0d unopt_cycle=%0d |skew|=%0d",
                                 c_opt, c_un, skew);
                    end
                end
            end

            if ((q_unopt.size() > 0) && (q_opt.size() == 0)) begin
                int t;
                t = q_unopt[0];
                if (cyc - t > MAX_SKEW_CYCLES) begin
                    popped_unopt = q_unopt.pop_front();
                    errors <= errors + 1;
                    $display("MISMATCH: missing OPT event for UNOPT cycle=%0d (waited %0d cycles > %0d)",
                             t, (cyc - t), MAX_SKEW_CYCLES);
                end
            end

            if ((q_opt.size() > 0) && (q_unopt.size() == 0)) begin
                int t;
                t = q_opt[0];
                if (cyc - t > MAX_SKEW_CYCLES) begin
                    popped_opt = q_opt.pop_front();
                    errors <= errors + 1;
                    $display("MISMATCH: missing UNOPT event for OPT cycle=%0d (waited %0d cycles > %0d)",
                             t, (cyc - t), MAX_SKEW_CYCLES);
                end
            end
        end
    end
endmodule



module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk;

    wire data_in, rst_n;
    stimulus_gen stim (
        .clk    (clk),
        .data_in(data_in),
        .rst_n  (rst_n)
    );

    wire match_opt, match_unopt;

    opt_model dut_opt (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(data_in),
        .sequence_detected(match_opt)
    );

    unopt_model dut_unopt (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(data_in),
        .sequence_detected(match_unopt)
    );

    wire [31:0] sb_errors, sb_matches, sb_opt_events, sb_unopt_events;
    wire [31:0] sb_drop_opt, sb_drop_unopt;

    scoreboard #(
        .MAX_SKEW_CYCLES(1),
        .QDEPTH(256)
    ) sb (
        .clk(clk),
        .resetn(rst_n),
        .dout_opt(match_opt),
        .dout_unopt(match_unopt),
        .errors(sb_errors),
        .match(sb_matches),
        .opt_events(sb_opt_events),
        .unopt_events(sb_unopt_events)
    );

    integer cycle;
    initial cycle = 0;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);
    end

    always @(posedge clk) begin
        cycle <= cycle + 1;

        $display("Time=%0t | Cycle=%0d | rst_n=%b | data_in=%b | opt=%b unopt=%b | sb_err=%0d sb_match=%0d opt_ev=%0d unopt_ev=%0d",
                 $time, cycle, rst_n, data_in, match_opt, match_unopt,
                 sb_errors, sb_matches, sb_opt_events, sb_unopt_events);

        if (cycle == 300) begin
            $finish;
        end
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", sb_errors, sb_unopt_events);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
