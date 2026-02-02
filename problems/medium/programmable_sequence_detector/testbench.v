// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps


module stimulus_gen (
    input  logic clk,
    output logic rstn,
    output logic [4:0] init,
    output logic din,
    output logic done
);
    integer tc, phase, bit_i, gap_i;

    function [4:0] pattern_at(input integer idx);
        case (idx % 7)
            0: pattern_at = 5'b10101;
            1: pattern_at = 5'b00001;
            2: pattern_at = 5'b10000;
            3: pattern_at = 5'b11111;
            4: pattern_at = 5'b00000;
            5: pattern_at = 5'b01010;
            default: pattern_at = 5'b11000;
        endcase
    endfunction

    initial begin
        done = 1'b0;
        rstn = 1'b0;
        init = 5'b0;
        din  = 1'b0;

        repeat (3) @(posedge clk);
        rstn = 1'b1;
        @(posedge clk);

        for (tc = 0; tc < 10; tc++) begin
            for (phase = 0; phase < 4; phase++) begin
                @(negedge clk);
                rstn = 1'b0;
                init = pattern_at(tc);
                din  = 1'b0;

                @(posedge clk);
                @(posedge clk);

                @(negedge clk);
                rstn = 1'b1;
                @(posedge clk);

                for (bit_i = 0; bit_i < 5; bit_i++) begin
                    @(negedge clk);
                    din = init[4 - bit_i];
                    @(posedge clk);
                end

                for (gap_i = 0; gap_i < 10; gap_i++) begin
                    @(negedge clk);
                    din = $random % 2;
                    @(posedge clk);
                end
            end
        end

        done = 1'b1;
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



module tb;

  reg  clk;
  wire rstn;
  wire [4:0] init;
  wire din;
  wire done;

  wire seen_opt;
  wire seen_unopt;

  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
  end

  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb);
  end

  stimulus_gen stim (
    .clk  (clk),
    .rstn (rstn),
    .init (init),
    .din  (din),
    .done (done)
  );

  opt_model dut_opt (
    .clk   (clk),
    .resetn(rstn),
    .init  (init),
    .din   (din),
    .seen  (seen_opt)
  );

  unopt_model dut_unopt (
    .clk   (clk),
    .resetn(rstn),
    .init  (init),
    .din   (din),
    .seen  (seen_unopt)
  );

  wire [31:0] sb_errors, sb_matches, sb_opt_events, sb_unopt_events;

  scoreboard #(
    .MAX_SKEW_CYCLES(1),
    .QDEPTH(256)
  ) sb (
    .clk         (clk),
    .resetn      (rstn),
    .dout_opt    (seen_opt),
    .dout_unopt  (seen_unopt),
    .errors      (sb_errors),
    .match       (sb_matches),
    .opt_events  (sb_opt_events),
    .unopt_events(sb_unopt_events)
  );

  integer cycles = 0;
  always @(posedge clk) begin
    cycles++;
    $display("T=%0t | C=%0d | rstn=%b | init=%b | din=%b | opt=%b unopt=%b | sb_err=%0d sb_match=%0d opt_ev=%0d un_ev=%0d | done=%b",
             $time, cycles, rstn, init, din, seen_opt, seen_unopt,
             sb_errors, sb_matches, sb_opt_events, sb_unopt_events, done);
  end

  initial begin
    @(posedge done);
    repeat (20) @(posedge clk);
    $finish;
  end

  initial begin
    #5_000_000;
    $display("TIMEOUT");
    $finish;
  end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", sb_errors, sb_unopt_events);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
