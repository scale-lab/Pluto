// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen #(parameter WIDTH=1) (
    input  wire              clk,
    input  wire              resetn,
    output reg  [WIDTH-1:0]  x
);
    initial x = {WIDTH{1'b0}};

    always @(posedge clk) begin
        if (!resetn) begin
            x <= {WIDTH{1'b0}};
        end else begin
            x <= $random;
        end
    end
endmodule


module scoreboard #(
    parameter int MAX_SKEW_CYCLES = 1,
    parameter int QDEPTH          = 256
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
    logic opt_event, unopt_event;

    int c_opt, c_un, skew;

    function automatic int iabs(input int x);
        if (x < 0) iabs = -x;
        else       iabs = x;
    endfunction

    task automatic push_opt(input int c);
        if (q_opt.size() < QDEPTH) begin
            q_opt.push_back(c);
            opt_events++;
        end else begin
            $display("ERROR: opt event queue overflow at cycle %0d (QDEPTH=%0d)", c, QDEPTH);
            errors++;
        end
    endtask

    task automatic push_unopt(input int c);
        if (q_unopt.size() < QDEPTH) begin
            q_unopt.push_back(c);
            unopt_events++;
        end else begin
            $display("ERROR: unopt event queue overflow at cycle %0d (QDEPTH=%0d)", c, QDEPTH);
            errors++;
        end
    endtask

    task automatic pop_pair_and_check;
        begin
            c_opt = q_opt.pop_front();
            c_un  = q_unopt.pop_front();
            skew  = iabs(c_opt - c_un);

            if (skew > MAX_SKEW_CYCLES) begin
                errors++;
                $display("MISMATCH: skew too large | opt_cycle=%0d unopt_cycle=%0d |skew|=%0d > %0d",
                         c_opt, c_un, skew, MAX_SKEW_CYCLES);
            end else begin
                match++;
                $display("OK: paired detection | opt_cycle=%0d unopt_cycle=%0d |skew|=%0d (<= %0d)",
                         c_opt, c_un, skew, MAX_SKEW_CYCLES);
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

            dout_opt_d   <= 1'b0;
            dout_unopt_d <= 1'b0;
            opt_event    <= 1'b0;
            unopt_event  <= 1'b0;

            q_opt.delete();
            q_unopt.delete();
        end else begin
            opt_event   <= dout_opt   & ~dout_opt_d;
            unopt_event <= dout_unopt & ~dout_unopt_d;

            dout_opt_d   <= dout_opt;
            dout_unopt_d <= dout_unopt;

            cyc <= cyc + 1;

            if (opt_event)   push_opt(cyc);
            if (unopt_event) push_unopt(cyc);

            while ((q_opt.size() > 0) && (q_unopt.size() > 0)) begin
                pop_pair_and_check();
            end

            if ((q_unopt.size() > 0) && (q_opt.size() == 0)) begin
                int t, dropped;
                t = q_unopt[0];
                if (cyc - t > MAX_SKEW_CYCLES) begin
                    dropped = q_unopt.pop_front();
                    errors  <= errors + 1;
                    $display("MISMATCH: missing OPT event for UNOPT cycle=%0d (waited %0d cycles > %0d)",
                             t, (cyc - t), MAX_SKEW_CYCLES);
                end
            end

            if ((q_opt.size() > 0) && (q_unopt.size() == 0)) begin
                int t, dropped;
                t = q_opt[0];
                if (cyc - t > MAX_SKEW_CYCLES) begin
                    dropped = q_opt.pop_front();
                    errors  <= errors + 1;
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

    reg rst_n = 0;
    initial begin
        repeat (3) @(posedge clk);
        rst_n = 1;
    end

    localparam int WIDTH         = 1;
    localparam int TOTAL_CYCLES  = 2000;     
    localparam int MAX_SKEW_CYCLES      = 1;       
    localparam int QDEPTH        = 256;

    wire [WIDTH-1:0] x_rand;
    wire data_in = x_rand[0];

    wire out_opt, out_unopt;

    stimulus_gen #(WIDTH) stim (
        .clk    (clk),
        .resetn (rst_n),
        .x      (x_rand)
    );

    opt_model opt (
        .clk      (clk),
        .rst_n    (rst_n),
        .data_in  (data_in),
        .data_out (out_opt)
    );

    unopt_model unopt (
        .clk      (clk),
        .rst_n    (rst_n),
        .data_in  (data_in),
        .data_out (out_unopt)
    );

    wire [31:0] sb_errors, sb_matches, sb_opt_events, sb_unopt_events;

    scoreboard #(
        .MAX_SKEW_CYCLES(MAX_SKEW_CYCLES),
        .QDEPTH(QDEPTH)
    ) sb (
        .clk       (clk),
        .resetn    (rst_n),
        .dout_opt  (out_opt),
        .dout_unopt(out_unopt),
        .errors    (sb_errors),
        .match     (sb_matches),
        .opt_events(sb_opt_events),
        .unopt_events(sb_unopt_events)
    );

    integer cyc;
    initial begin
        cyc = 0;
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);
    end

    always @(posedge clk) begin
        cyc <= cyc + 1;

        $display("Time=%0t | Cycle=%0d | rst_n=%b | din=%b | opt=%b unopt=%b | sb_err=%0d sb_match=%0d opt_ev=%0d un_ev=%0d",
                 $time, cyc, rst_n, data_in, out_opt, out_unopt,
                 sb_errors, sb_matches, sb_opt_events, sb_unopt_events);

        if (cyc >= TOTAL_CYCLES) $finish;
    end

    initial begin
        #10000000
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", sb_errors, sb_unopt_events);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
