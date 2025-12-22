// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
  input clk,
  input resetn,
  input load_new
);
endmodule

module tb();

  reg clk = 0;
  initial forever #5 clk = ~clk; 

  reg resetn = 0;
  initial begin
    #20 resetn = 1;
  end

  parameter MAX_WAIT_CYCLES = 50;
  parameter TOTAL_VECTORS   = 200;

  wire fizz_opt, buzz_opt, fizzbuzz_opt;
  wire fizz_unopt, buzz_unopt, fizzbuzz_unopt;
  reg  load_new = 0;

  integer errors = 0;
  integer test_vector = 0;
  integer wait_cycles = 0;
  integer total_cycles = 0;

  localparam IDLE = 2'b00;
  localparam LOAD_VECTOR = 2'b01;
  localparam WAIT_MATCH  = 2'b10;
  localparam VECTOR_DONE = 2'b11;

  reg [1:0] state = IDLE, next_state;

  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(1, clk, resetn, fizz_opt, buzz_opt, fizzbuzz_opt,
                 fizz_unopt, buzz_unopt, fizzbuzz_unopt,
                 state, test_vector, wait_cycles);
  end

  wire tb_match_raw = (fizz_opt === fizz_unopt) &&
                      (buzz_opt === buzz_unopt) &&
                      (fizzbuzz_opt === fizzbuzz_unopt);


  reg wait_fizz, wait_buzz, wait_fizzbuzz;

  wire tb_match_strict = tb_match_raw && !(wait_fizz | wait_buzz | wait_fizzbuzz);

  stimulus_gen stim (
    .clk(clk),
    .resetn(resetn),
    .load_new(load_new)
  );

  opt_model opt_model (
    .clk(clk),
    .resetn(resetn),
    .fizz(fizz_opt),
    .buzz(buzz_opt),
    .fizzbuzz(fizzbuzz_opt)
  );

  unopt_model unopt_model (
    .clk(clk),
    .resetn(resetn),
    .fizz(fizz_unopt),
    .buzz(buzz_unopt),
    .fizzbuzz(fizzbuzz_unopt)
  );

  always @(*) begin
    next_state = state;
    case (state)
      IDLE: begin
        if (resetn && test_vector < TOTAL_VECTORS)
          next_state = LOAD_VECTOR;
      end

      LOAD_VECTOR: begin
        next_state = WAIT_MATCH;
      end

      WAIT_MATCH: begin
        if (tb_match_strict)
          next_state = VECTOR_DONE;
        else if (wait_cycles >= MAX_WAIT_CYCLES)
          next_state = VECTOR_DONE;  // Timeout -> fail this vector
      end

      VECTOR_DONE: begin
        if (test_vector < TOTAL_VECTORS)
          next_state = LOAD_VECTOR;
        else
          next_state = IDLE;
      end
    endcase
  end

  always @(posedge clk or negedge resetn) begin
    if (!resetn) begin
      state        <= IDLE;
      test_vector  <= 0;
      wait_cycles  <= 0;
      errors       <= 0;
      load_new     <= 0;
      total_cycles <= 0;
      wait_fizz    <= 1'b0;
      wait_buzz    <= 1'b0;
      wait_fizzbuzz<= 1'b0;
    end else begin
      state        <= next_state;
      total_cycles <= total_cycles + 1;

      case (state)
        IDLE: begin
          wait_cycles   <= 0;
          load_new      <= 0;
          wait_fizz     <= 1'b0;
          wait_buzz     <= 1'b0;
          wait_fizzbuzz <= 1'b0;
        end

        LOAD_VECTOR: begin
          load_new     <= 1;
          wait_cycles  <= 0;
          test_vector  <= test_vector + 1;

          wait_fizz     <= 1'b0;
          wait_buzz     <= 1'b0;
          wait_fizzbuzz <= 1'b0;

          $display("Time=%0t | Testing cycle %0d | fizz_opt=%b | buzz_opt=%b | fizzbuzz_opt=%b",
                   $time, test_vector + 1, fizz_opt, buzz_opt, fizzbuzz_opt);
        end

        WAIT_MATCH: begin
          load_new    <= 0;
          wait_cycles <= wait_cycles + 1;

          if (fizz_unopt && !fizz_opt)        wait_fizz     <= 1'b1;
          if (buzz_unopt && !buzz_opt)        wait_buzz     <= 1'b1;
          if (fizzbuzz_unopt && !fizzbuzz_opt)wait_fizzbuzz <= 1'b1;

          if (fizz_opt)        wait_fizz     <= 1'b0;
          if (buzz_opt)        wait_buzz     <= 1'b0;
          if (fizzbuzz_opt)    wait_fizzbuzz <= 1'b0;

          if (tb_match_strict) begin
            $display("Time=%0t | Cycle %0d | fizz_opt=%b | buzz_opt=%b | fizzbuzz_opt=%b | fizz_unopt=%b | buzz_unopt=%b | fizzbuzz_unopt=%b | MATCH after %0d cycles",
                     $time, test_vector, fizz_opt, buzz_opt, fizzbuzz_opt,
                     fizz_unopt, buzz_unopt, fizzbuzz_unopt, wait_cycles);
          end else if (wait_cycles >= MAX_WAIT_CYCLES) begin
            $display("Time=%0t | Cycle %0d | fizz_opt=%b | buzz_opt=%b | fizzbuzz_opt=%b | fizz_unopt=%b | buzz_unopt=%b | fizzbuzz_unopt=%b | TIMEOUT after %0d cycles (pending waits: fizz=%0b buzz=%0b fizzbuzz=%0b)",
                     $time, test_vector, fizz_opt, buzz_opt, fizzbuzz_opt,
                     fizz_unopt, buzz_unopt, fizzbuzz_unopt, wait_cycles,
                     wait_fizz, wait_buzz, wait_fizzbuzz);
            errors <= errors + 1;
          end
        end

        VECTOR_DONE: begin
          if (test_vector >= TOTAL_VECTORS) begin
            $display("=====================================");
            $display("Simulation completed.");
            $display("Total test vectors: %0d", TOTAL_VECTORS);
            $display("Failed vectors (timeouts): %0d", errors);
            $display("Success rate: %0.1f%%", (TOTAL_VECTORS - errors) * 100.0 / TOTAL_VECTORS);
            $display("Total simulation cycles: %0d", total_cycles);
			$display("Total mismatches: %1d out of %1d samples", errors, TOTAL_VECTORS);
            $display("Simulation finished at %0d ps", $time);
            $display("=====================================");
            $finish;
          end
        end
      endcase
    end
  end

  initial begin
    #10000000
    $display("GLOBAL TIMEOUT - Simulation took too long");
    $display("Completed %0d out of %0d vectors", test_vector, TOTAL_VECTORS);
    $display("Failed vectors: %0d", errors);
    $finish();
  end

endmodule
