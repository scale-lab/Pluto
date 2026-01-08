// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns/1ps

module stimulus_gen (
  input clk,
  input resetn,
  input start_random,
  output reg [31:0] a,
  output reg [31:0] b
);
  parameter Q = 15;
  parameter N = 32;
  localparam M = N-1;
  
  integer test_phase;
  integer random_count;
  
  function [N-1:0] SM;
      input s;              
      input [M-1:0] mag;     
      begin
          SM = {s, mag};
      end
  endfunction
  
  initial begin
      a = 0;
      b = 0;
      test_phase = 0;
      random_count = 0;
  end
  
  always @(posedge clk) begin
      if (!resetn) begin
          a <= 0;
          b <= 0;
          test_phase <= 0;
          random_count <= 0;
      end
      else if (!start_random) begin
          case (test_phase)
              0: begin
                  a <= SM(1'b0, {M{1'b0}});
                  b <= SM(1'b0, {M{1'b0}});
              end
              1: begin
                  a <= SM(1'b1, {M{1'b0}});
                  b <= SM(1'b0, {M{1'b0}});
              end
              2: begin
                  a <= SM(1'b0, {M{1'b0}});
                  b <= SM(1'b1, {M{1'b0}});
              end
              3: begin
                  a <= SM(1'b0, 32'h0000_0100 & {M{1'b1}});
                  b <= SM(1'b0, 32'h0000_0020 & {M{1'b1}});
              end
              4: begin
                  a <= SM(1'b1, 32'h0000_0100 & {M{1'b1}});
                  b <= SM(1'b1, 32'h0000_0020 & {M{1'b1}});
              end
              5: begin
                  a <= SM(1'b0, {M{1'b1}});
                  b <= SM(1'b0, 32'h0000_0001 & {M{1'b1}});
              end
              6: begin
                  a <= SM(1'b1, {M{1'b1}});
                  b <= SM(1'b1, 32'h0000_0001 & {M{1'b1}});
              end
              7: begin
                  a <= SM(1'b0, 32'h0000_00FF & {M{1'b1}});
                  b <= SM(1'b1, 32'h0000_00FF & {M{1'b1}});
              end
              8: begin
                  a <= SM(1'b1, 32'h1234_5678 & {M{1'b1}});
                  b <= SM(1'b0, 32'h1234_5678 & {M{1'b1}});
              end
              9: begin
                  a <= SM(1'b0, (1000 & {M{1'b1}}));
                  b <= SM(1'b1, (250  & {M{1'b1}}));
              end
              10: begin
                  a <= SM(1'b1, (4096 & {M{1'b1}}));
                  b <= SM(1'b0, (256  & {M{1'b1}}));
              end
              11: begin
                  a <= SM(1'b0, (250  & {M{1'b1}}));
                  b <= SM(1'b1, (1000 & {M{1'b1}}));
              end
              12: begin
                  a <= SM(1'b1, (256  & {M{1'b1}}));
                  b <= SM(1'b0, (4096 & {M{1'b1}}));
              end
              13: begin
                  a <= SM(1'b0, {M{1'b1}});
                  b <= SM(1'b0, {M{1'b0}});
              end
              14: begin
                  a <= SM(1'b1, {M{1'b1}});
                  b <= SM(1'b0, {M{1'b0}});
              end
          endcase
          test_phase <= test_phase + 1;
      end
      else begin
          a <= {($random % 2) ? 1'b1 : 1'b0, $random};
          b <= {($random % 2) ? 1'b1 : 1'b0, $random};
          random_count <= random_count + 1;
      end
  end
endmodule

module tb();
  parameter Q = 15;
  parameter N = 32;
  localparam M = N-1;
  parameter RANDOM_ITERS = 5000;
  
  reg clk = 0;
  reg resetn = 0;
  initial forever #5 clk = ~clk;
  
  wire [N-1:0] a, b;
  wire [N-1:0] c_opt, c_unopt;
  
  integer errors = 0;
  integer clocks = 0;
  integer total_cycles;
  reg start_random = 0;
  
  initial begin
      total_cycles = 15 + RANDOM_ITERS + 5; 
      $dumpfile("wave.vcd");
      $dumpvars(1, clk, resetn, a, b, c_opt, c_unopt);
  end
  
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
  
  wire [N-1:0] gold = sm_add_gold(a, b);
  wire tb_match = (c_opt === gold) && (c_unopt === gold);
  
  stimulus_gen #(.Q(Q), .N(N)) stim (
    .clk(clk),
    .resetn(resetn),
    .start_random(start_random),
    .a(a),
    .b(b)
  );
  
  opt_model #(.Q(Q), .N(N)) u_opt (
    .a(a),
    .b(b),
    .c(c_opt)
  );
  
  unopt_model #(.Q(Q), .N(N)) u_unopt (
    .a(a),
    .b(b),
    .c(c_unopt)
  );
  
  initial begin
    resetn = 0;
    #20 resetn = 1;
  end
  
  always @(posedge clk) begin
    if (resetn) begin
        clocks = clocks + 1;
        
        if (clocks == 15) begin
            start_random = 1;
        end
        
        if (!tb_match) begin
            errors = errors + 1;
        end
        
        $display("Time=%0t | Cycle=%0d | a={s=%b,mag=%h} | b={s=%b,mag=%h} | opt={s=%b,mag=%h} | unopt={s=%b,mag=%h} | gold={s=%b,mag=%h} | match=%b |",
            $time, clocks, a[N-1], a[M-1:0], b[N-1], b[M-1:0], 
            c_opt[N-1], c_opt[M-1:0], c_unopt[N-1], c_unopt[M-1:0],
            gold[N-1], gold[M-1:0], tb_match);
        
        if (clocks >= total_cycles) begin
            $finish;
        end
    end
  end
  
  initial begin
      #10000000;
      $display("TIMEOUT");
      $finish();
  end

  final begin
    $display("Simulation completed.");
    $display("Total mismatches: %0d out of %0d samples", errors, clocks);
    $display("Simulation finished at %0d ps", $time);
  end

endmodule