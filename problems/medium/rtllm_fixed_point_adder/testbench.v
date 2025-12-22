// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns/1ps

module tb;

  parameter Q = 15;
  parameter N = 32;
  localparam M = N-1;
  parameter RANDOM_ITERS = 5000;

  reg  [N-1:0] a, b;
  wire [N-1:0] c_opt;
  wire [N-1:0] c_unopt;

  opt_model   #(.Q(Q), .N(N)) u_opt   (.a(a), .b(b), .c(c_opt));
  unopt_model #(.Q(Q), .N(N)) u_unopt (.a(a), .b(b), .c(c_unopt));

  function [N-1:0] SM;
    input s;              
    input [M-1:0] mag;     
    begin
      SM = {s, mag};
    end
  endfunction

  function [N-1:0] sm_add_gold;
    input [N-1:0] A, B;
    reg        sa, sb;
    reg [M-1:0] ma, mb;
    reg [M-1:0] mag_out;
    reg        sgn_out;
    begin
      sa = A[N-1];  sb = B[N-1];
      ma = A[M-1:0]; mb = B[M-1:0];

      if (sa == sb) begin
        mag_out = ma + mb;   
        sgn_out = sa;
      end else begin
        if (ma == mb) begin
          mag_out = {M{1'b0}};
          sgn_out = 1'b0;       
        end else if (ma > mb) begin
          mag_out = ma - mb;
          sgn_out = sa;        
        end else begin
          mag_out = mb - ma;
          sgn_out = sb;
        end
      end

      sm_add_gold = {sgn_out, mag_out};
    end
  endfunction

  integer samples;        
  integer mismatches_total;
  integer mismatches_opt;  
  integer mismatches_unopt; 

  task check_once;
    input [N-1:0] A;
    input [N-1:0] B;
    reg   [N-1:0] gold;
    reg           mis_opt, mis_unopt;
    begin
      a = A; b = B;
      #1; 

      gold    = sm_add_gold(A, B);
      mis_opt = (c_opt   !== gold);
      mis_unopt = (c_unopt !== gold);

      samples = samples + 1;
      if (mis_opt)   mismatches_opt   = mismatches_opt   + 1;
      if (mis_unopt) mismatches_unopt = mismatches_unopt + 1;
      if (mis_opt || mis_unopt) mismatches_total = mismatches_total + 1;

      $display("------------------------------------------------------------");
      $display("Sample %0d:", samples);
      $display("  a     = {s=%0d, mag=0x%0h}", A[N-1], A[M-1:0]);
      $display("  b     = {s=%0d, mag=0x%0h}", B[N-1], B[M-1:0]);
      $display("  opt   = {s=%0d, mag=0x%0h}%s",
               c_opt[N-1],   c_opt[M-1:0],   (mis_opt   ? "  <-- MISMATCH vs GOLD" : ""));
      $display("  unopt = {s=%0d, mag=0x%0h}%s",
               c_unopt[N-1], c_unopt[M-1:0], (mis_unopt ? "  <-- MISMATCH vs GOLD" : ""));
      $display("  gold  = {s=%0d, mag=0x%0h}", gold[N-1],    gold[M-1:0]);
    end
  endtask

  task run_directed;
    reg [N-1:0] A, B;
    reg [M-1:0] K_0100, K_0020, K_FF, K_12345678, K_ONE, K_ALL1;
    begin
      K_0100      = 32'h0000_0100 & {M{1'b1}};
      K_0020      = 32'h0000_0020 & {M{1'b1}};
      K_FF        = 32'h0000_00FF & {M{1'b1}};
      K_12345678  = 32'h1234_5678 & {M{1'b1}};
      K_ONE       = 32'h0000_0001 & {M{1'b1}};
      K_ALL1      = {M{1'b1}};

      check_once(SM(1'b0, {M{1'b0}}), SM(1'b0, {M{1'b0}}));
      check_once(SM(1'b1, {M{1'b0}}), SM(1'b0, {M{1'b0}}));
      check_once(SM(1'b0, {M{1'b0}}), SM(1'b1, {M{1'b0}}));

      check_once(SM(1'b0, K_0100), SM(1'b0, K_0020));
      check_once(SM(1'b1, K_0100), SM(1'b1, K_0020));

      check_once(SM(1'b0, K_ALL1), SM(1'b0, K_ONE));
      check_once(SM(1'b1, K_ALL1), SM(1'b1, K_ONE));

      check_once(SM(1'b0, K_FF),       SM(1'b1, K_FF));
      check_once(SM(1'b1, K_12345678), SM(1'b0, K_12345678));

      check_once(SM(1'b0, (1000 & {M{1'b1}})), SM(1'b1, (250  & {M{1'b1}})));
      check_once(SM(1'b1, (4096 & {M{1'b1}})), SM(1'b0, (256  & {M{1'b1}})));

      check_once(SM(1'b0, (250  & {M{1'b1}})), SM(1'b1, (1000 & {M{1'b1}})));
      check_once(SM(1'b1, (256  & {M{1'b1}})), SM(1'b0, (4096 & {M{1'b1}})));

      check_once(SM(1'b0, K_ALL1), SM(1'b0, {M{1'b0}}));
      check_once(SM(1'b1, K_ALL1), SM(1'b0, {M{1'b0}}));
    end
  endtask

  task run_random;
    integer i;
    reg signA, signB;
    reg [M-1:0] magA, magB;
    reg [N-1:0] A, B;
    begin
      for (i = 0; i < RANDOM_ITERS; i = i + 1) begin
        signA = $random;
        signB = $random;
        magA  = $random;
        magB  = $random;
        A = { (signA ? 1'b1 : 1'b0), magA };
        B = { (signB ? 1'b1 : 1'b0), magB };
        check_once(A, B);
      end
    end
  endtask

  initial begin
    samples           = 0;
    mismatches_total  = 0;
    mismatches_opt    = 0;
    mismatches_unopt  = 0;

    a = {N{1'b0}};
    b = {N{1'b0}};
    #1;

    $display("==== Sign-Magnitude Adder TB (N=%0d, M=%0d) ====", N, M);

    run_directed;
    run_random;

    $display("Simulation completed.");
    $display("Total mismatches: %1d out of %1d samples",
             mismatches_total, samples);
    $display("Simulation finished at %0t ps", $time);

    $display("Breakdown: opt=%0d  unopt=%0d", mismatches_opt, mismatches_unopt);

    $finish;
  end

endmodule
