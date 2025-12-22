// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module tb;

  reg        clk;
  reg        rstn;        
  reg  [4:0] init;      
  reg        din;       

  wire       seen_opt;
  wire       seen_unopt;

  integer errors;
  integer errortime;
  integer clocks;     

  integer tc;                
  parameter TOTAL_CASES = 10;
  parameter MAX_WAIT_CYCLES = 10; 

  reg [31:0] din_sequence;     
  reg [4:0] next_pattern;

  integer pattern_bit_cnt;
  integer random_cnt;
  integer emit_phase;
  integer wait_cycles;

  reg saw_opt_pulse;
  reg saw_unopt_pulse;
  integer opt_detect_cycle;
  integer unopt_detect_cycle;

  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;  
  end

  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(1, clk, rstn, init, din, seen_opt, seen_unopt, tc);
  end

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

  function [4:0] pattern_at;
    input integer idx;
    begin
      case (idx % 7)
        0: pattern_at = 5'b10101; 
        1: pattern_at = 5'b00001;
        2: pattern_at = 5'b10000; 
        3: pattern_at = 5'b11111; 
        4: pattern_at = 5'b00000; 
        5: pattern_at = 5'b01010; 
        default: pattern_at = 5'b11000;
      endcase
    end
  endfunction

  always @(posedge clk) begin
    clocks = clocks + 1;
    din_sequence = {din_sequence[30:0], din};
    
    $display("T=%5t | C=%3d | rstn=%b | init=%b | din=%b | opt=%b | unopt=%b | seq=%b",
             $time, clocks, rstn, init, din, seen_opt, seen_unopt, din_sequence[4:0]);
  end

  initial begin
    rstn = 1'b1;
    init = 5'b0;
    din = 1'b0;
    errors = 0;
    errortime = 0;
    clocks = 0;
    din_sequence = 32'h0;
    tc = 0;
    wait_cycles = 0;
    pattern_bit_cnt = 0;
    random_cnt = 0;
    emit_phase = 0;
    saw_opt_pulse = 0;
    saw_unopt_pulse = 0;
    opt_detect_cycle = -1;
    unopt_detect_cycle = -1;

    $display("\n========================================");
    $display("Clock-Cycle Agnostic Sequence Detector TB");
    $display("========================================\n");
    
    repeat(3) @(posedge clk);

    for (tc = 0; tc < TOTAL_CASES; tc = tc + 1) begin
      next_pattern = pattern_at(tc);
      $display("\n=== Test Case %0d: pattern=%b ===", tc, next_pattern);
      
      for (emit_phase = 0; emit_phase < 4; emit_phase = emit_phase + 1) begin
        
        $display("\n--- Phase %0d ---", emit_phase);
        
        $display("Applying reset with init=%b", next_pattern);
        @(negedge clk);  
        rstn = 1'b0;
        init = next_pattern;
        din = 1'b0;
        
        @(posedge clk);
        @(posedge clk);
        
        @(negedge clk);
        rstn = 1'b1;
        @(posedge clk); 
        
        $display("Sending pattern %b (MSB first):", init);
        
        saw_opt_pulse = 0;
        saw_unopt_pulse = 0;
        opt_detect_cycle = -1;
        unopt_detect_cycle = -1;
        
        for (pattern_bit_cnt = 0; pattern_bit_cnt < 5; pattern_bit_cnt = pattern_bit_cnt + 1) begin
          @(negedge clk);
          din = init[4 - pattern_bit_cnt];
          
          @(posedge clk);
          
          if (seen_opt && !saw_opt_pulse) begin
            $display("  *** OPT DETECTED at bit %0d (cycle %0d) ***", 
                     pattern_bit_cnt, clocks);
            saw_opt_pulse = 1;
            opt_detect_cycle = clocks;
          end
          if (seen_unopt && !saw_unopt_pulse) begin
            $display("  *** UNOPT DETECTED at bit %0d (cycle %0d) ***", 
                     pattern_bit_cnt, clocks);
            saw_unopt_pulse = 1;
            unopt_detect_cycle = clocks;
          end
        end
        
        $display("Waiting for detection pulses...");
        wait_cycles = 0;
        
        while (wait_cycles < MAX_WAIT_CYCLES && (!saw_opt_pulse || !saw_unopt_pulse)) begin
          @(negedge clk);
          din = $random % 2;
          
          @(posedge clk);
          wait_cycles = wait_cycles + 1;
          
          if (seen_opt && !saw_opt_pulse) begin
            $display("  *** OPT DETECTED at wait+%0d (cycle %0d) ***", 
                     wait_cycles, clocks);
            saw_opt_pulse = 1;
            opt_detect_cycle = clocks;
          end
          if (seen_unopt && !saw_unopt_pulse) begin
            $display("  *** UNOPT DETECTED at wait+%0d (cycle %0d) ***", 
                     wait_cycles, clocks);
            saw_unopt_pulse = 1;
            unopt_detect_cycle = clocks;
          end
        end
        
        $display("\nResults:");
        if (saw_opt_pulse && saw_unopt_pulse) begin
          integer diff;
          diff = opt_detect_cycle - unopt_detect_cycle;
          if (diff < 0) diff = -diff;
          $display("  ✓ PASS: Both detected (opt@%0d, unopt@%0d, diff=%0d)",
                   opt_detect_cycle, unopt_detect_cycle, diff);
        end else if (!saw_opt_pulse && !saw_unopt_pulse) begin
          $display("  ✗ FAIL: Neither detected pattern %b", init);
          errors = errors + 1;
          if (errors == 1) errortime = $time;
        end else begin
          if (saw_opt_pulse) begin
            $display("  ✗ FAIL: Only OPT detected @%0d", opt_detect_cycle);
          end else begin
            $display("  ✗ FAIL: Only UNOPT detected @%0d", unopt_detect_cycle);
          end
          errors = errors + 1;
          if (errors == 1) errortime = $time;
        end
        
        for (random_cnt = 0; random_cnt < 10; random_cnt = random_cnt + 1) begin
          @(negedge clk);
          din = $random % 2;
          @(posedge clk);
        end
      end
    end

    #100;
    $display("\n========================================");
    $display("Final Report:");
    $display("  Total cycles: %0d", clocks);
    $display("  Total errors: %0d", errors);
    $display("Total mismatches: %0d out of %0d samples", errors, clocks);
    if (errors == 0)
      $display("  ✓ ALL TESTS PASSED!");
    else
      $display("  ✗ TESTS FAILED (first error at %0t)", errortime);
    $display("========================================\n");
    $finish;
  end

  initial begin
    #5000000;
    $display("\nTIMEOUT");
    $finish;
  end

endmodule