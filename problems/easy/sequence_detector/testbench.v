// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input clk,
    input resetn,
    output reg din
);
    reg [3:0] counter;
    
    initial begin
        counter = 0;
        din = 0;
    end
    
    always @(posedge clk) begin
        if (!resetn) begin
            counter <= 0;
            din <= 0;
        end else begin
            counter <= counter + 1;
            
            case (counter)
                4'd3: din <= 1;
                4'd4: din <= 0;
                4'd5: din <= 1;
                4'd6: din <= 0; 
                default: din <= $random & 1; 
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
    logic opt_event, unopt_event;

    int c_opt, c_un, skew;

    int skew_ref;
    bit skew_ref_valid;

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
                    $display("OK: paired detection | opt_cycle=%0d unopt_cycle=%0d |skew|=%0d (consistent)",
                             c_opt, c_un, skew);
                end
            end
        end
    endtask

    int popped_opt, popped_unopt;

    always @(posedge clk) begin
        opt_event   <= dout_opt   & ~dout_opt_d;
        unopt_event <= dout_unopt & ~dout_unopt_d;

        dout_opt_d   <= dout_opt;
        dout_unopt_d <= dout_unopt;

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

            skew_ref       <= 0;
            skew_ref_valid <= 1'b0;
        end else begin
            cyc <= cyc + 1;

            if (opt_event)   push_opt(cyc);
            if (unopt_event) push_unopt(cyc);

            while ((q_opt.size() > 0) && (q_unopt.size() > 0)) begin
                pop_pair_and_check();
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
    reg clk;
    reg resetn;
    wire din;

    wire dout_opt, dout_unopt;

    wire [31:0] sb_errors, sb_matches, sb_opt_events, sb_unopt_events;

    integer clocks;
    integer total_cycles;

    initial begin
        clk = 0;
        resetn = 0;
        clocks = 0;
        total_cycles = 200;
    end

    initial forever #5 clk = ~clk;

    initial begin
        #10 resetn = 1;
    end

    stimulus_gen stimulus (
        .clk(clk),
        .resetn(resetn),
        .din(din)
    );

    opt_model opt_model_i (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .dout(dout_opt)
    );

    unopt_model unopt_model_i (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .dout(dout_unopt)
    );

    scoreboard #(
        .MAX_SKEW_CYCLES(1),
        .QDEPTH(64)
    ) sb (
        .clk(clk),
        .resetn(resetn),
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
        $display("Time=%0t | Cycle=%0d | resetn=%b | din=%b | opt=%b | unopt=%b | sb_err=%0d sb_match=%0d",
                 $time, clocks, resetn, din, dout_opt, dout_unopt, sb_errors, sb_matches);

        if (clocks >= total_cycles) begin
            $finish;
        end
    end

    initial begin
        #1000000
        $display("TIMEOUT");
        $finish;
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", sb_errors, sb_unopt_events);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule