// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.

`timescale 1 ps/1 ps

module stimulus_gen (
  input  logic clk,
  input  logic resetn
);
endmodule


module scoreboard_fizzbuzz #(
  parameter int TOTAL_RESULTS = 200,
  parameter int MAX_CYCLES    = 100
)(
  input  logic clk,
  input  logic resetn,

  input  logic fizz_opt,
  input  logic buzz_opt,
  input  logic fizzbuzz_opt,

  input  logic fizz_unopt,
  input  logic buzz_unopt,
  input  logic fizzbuzz_unopt,

  output logic [31:0] errors
);

  int cycles;
  int compared;
  int opt_seen, unopt_seen;
  logic started;

  logic [2:0] opt_q[$];
  logic [2:0] unopt_q[$];

  logic [2:0] opt_prev, unopt_prev;
  logic       opt_prev_valid, unopt_prev_valid;

  always_ff @(posedge clk) begin
    if (!resetn) begin
      started     <= 1'b0;
    end else begin
      started     <= 1'b1;
    end
  end

  logic opt_event, unopt_event;
  logic [2:0] opt_now, unopt_now;

  always_comb begin
    opt_now   = {fizz_opt,   buzz_opt,   fizzbuzz_opt};
    unopt_now = {fizz_unopt, buzz_unopt, fizzbuzz_unopt};

    opt_event   = started && opt_prev_valid   && (opt_now   !== opt_prev);
    unopt_event = started && unopt_prev_valid && (unopt_now !== unopt_prev);
  end

  always @(posedge clk) begin
    if (!resetn) begin
      cycles          <= 0;
      compared        <= 0;
      errors          <= 0;
      opt_seen        <= 0;
      unopt_seen      <= 0;
      opt_q.delete();
      unopt_q.delete();

      opt_prev        <= '0;
      unopt_prev      <= '0;
      opt_prev_valid  <= 1'b0;
      unopt_prev_valid<= 1'b0;
    end else begin
      cycles <= cycles + 1;

      opt_prev        <= opt_now;
      unopt_prev      <= unopt_now;
      opt_prev_valid  <= 1'b1;
      unopt_prev_valid<= 1'b1;

      if (opt_event) begin
        opt_q.push_back(opt_now);
        opt_seen <= opt_seen + 1;
      end

      if (unopt_event) begin
        unopt_q.push_back(unopt_now);
        unopt_seen <= unopt_seen + 1;
      end

      if ((compared < TOTAL_RESULTS) && (opt_q.size() > 0) && (unopt_q.size() > 0)) begin
        logic [2:0] o, u;
        o = opt_q.pop_front();
        u = unopt_q.pop_front();

        if (o !== u) begin
          errors <= errors + 1;
          $display("Time=%0t | Result %0d | opt={fizz=%b buzz=%b fizzbuzz=%b} | unopt={fizz=%b buzz=%b fizzbuzz=%b}  | MISMATCH",
                   $time, compared+1, o[2], o[1], o[0], u[2], u[1], u[0]);
        end else begin
          $display("Time=%0t | Result %0d | opt={fizz=%b buzz=%b fizzbuzz=%b} | unopt={fizz=%b buzz=%b fizzbuzz=%b}  | MATCH",
                   $time, compared+1, o[2], o[1], o[0], u[2], u[1], u[0]);
        end

        compared <= compared + 1;
      end

      if (compared >= TOTAL_RESULTS) begin
        $display("DONE at Time=%0t | errors=%0d / results=%0d | cycles=%0d | opt_seen=%0d unopt_seen=%0d | q_depths: opt=%0d unopt=%0d",
                 $time, errors, compared, cycles, opt_seen, unopt_seen, opt_q.size(), unopt_q.size());
        $finish;
      end

      if (cycles >= MAX_CYCLES) begin
        $display("TIMEOUT at Time=%0t | compared=%0d / %0d | opt_seen=%0d unopt_seen=%0d | q_depths: opt=%0d unopt=%0d",
                 $time, compared, TOTAL_RESULTS, opt_seen, unopt_seen, opt_q.size(), unopt_q.size());
        errors <= errors + 1;
        $finish;
      end
    end
  end

endmodule


module tb;

  logic clk = 1'b0;
  always #5 clk = ~clk;

  logic resetn;
  initial begin
    resetn = 1'b0;
    #30 resetn = 1'b1;
    #200 resetn = 1'b0;
    #200 resetn = 1'b1;
  end

  localparam int TOTAL_RESULTS = 200;
  localparam int MAX_CYCLES    = 200000;

  logic fizz_opt, buzz_opt, fizzbuzz_opt;
  logic fizz_unopt, buzz_unopt, fizzbuzz_unopt;

  logic [31:0] errors;

  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb);
  end

  stimulus_gen stim (
    .clk   (clk),
    .resetn(resetn)
  );

  opt_model #(
    .MAX_CYCLES(97)
  ) opt_u (
    .clk      (clk),
    .resetn   (resetn),
    .fizz     (fizz_opt),
    .buzz     (buzz_opt),
    .fizzbuzz (fizzbuzz_opt)
  );

  unopt_model #(
    .MAX_CYCLES(97)
  ) unopt_u (
    .clk      (clk),
    .resetn   (resetn),
    .fizz     (fizz_unopt),
    .buzz     (buzz_unopt),
    .fizzbuzz (fizzbuzz_unopt)
  );

  scoreboard_fizzbuzz #(
    .TOTAL_RESULTS(TOTAL_RESULTS),
    .MAX_CYCLES   (MAX_CYCLES)
  ) sb (
    .clk          (clk),
    .resetn       (resetn),

    .fizz_opt     (fizz_opt),
    .buzz_opt     (buzz_opt),
    .fizzbuzz_opt (fizzbuzz_opt),

    .fizz_unopt   (fizz_unopt),
    .buzz_unopt   (buzz_unopt),
    .fizzbuzz_unopt(fizzbuzz_unopt),

    .errors       (errors)
  );

  final begin
    $display("Simulation completed.");
    $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_RESULTS);
    $display("Simulation finished at %0d ps", $time);
  end

endmodule
