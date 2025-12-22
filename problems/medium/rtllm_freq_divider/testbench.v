// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns/1ps

module tb;

  reg CLK_in = 1'b0;
  initial forever #5 CLK_in = ~CLK_in; 

  reg RST = 1'b1;
  initial begin
    RST = 1'b1;
    #35;                  
    RST = 1'b0;
  end

  wire o_CLK50, o_CLK10, o_CLK1;  
  wire u_CLK50, u_CLK10, u_CLK1; 

  opt_model dut_opt (
    .CLK_in (CLK_in),
    .RST    (RST),
    .CLK_50 (o_CLK50),
    .CLK_10 (o_CLK10),
    .CLK_1  (o_CLK1)
  );

  unopt_model dut_unopt (
    .CLK_in (CLK_in),
    .RST    (RST),
    .CLK_50 (u_CLK50),
    .CLK_10 (u_CLK10),
    .CLK_1  (u_CLK1)
  );

  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb);
  end

  integer cycles         = 0;
  integer total_cycles   = 2000;  
  integer errors_total   = 0;
  integer err_50         = 0;
  integer err_10         = 0;
  integer err_1          = 0;
  integer first_err_time = 0;
  bit started = 0;

  initial begin
    @(negedge RST);
    @(posedge CLK_in);  
  end

  always @(posedge CLK_in) begin
    if (started && !RST) begin
      cycles = cycles + 1;

      if (o_CLK50 !== u_CLK50) begin
        if (errors_total == 0) first_err_time = $time;
        errors_total = errors_total + 1;
        err_50       = err_50 + 1;
        $display("MISMATCH /2 @ t=%0t cyc=%0d : opt=%b unopt=%b",
                 $time, cycles, o_CLK50, u_CLK50);
      end

      if (o_CLK10 !== u_CLK10) begin
        if (errors_total == 0) first_err_time = $time;
        errors_total = errors_total + 1;
        err_10       = err_10 + 1;
        $display("MISMATCH /10 @ t=%0t cyc=%0d : opt=%b unopt=%b",
                 $time, cycles, o_CLK10, u_CLK10);
      end

      if (o_CLK1 !== u_CLK1) begin
        if (errors_total == 0) first_err_time = $time;
        errors_total = errors_total + 1;
        err_1        = err_1 + 1;
        $display("MISMATCH /100 @ t=%0t cyc=%0d : opt=%b unopt=%b",
                 $time, cycles, o_CLK1, u_CLK1);
      end

      $display("t=%0t cyc=%0d | OPT {/2=%b /10=%b /100=%b} | UNOPT {/2=%b /10=%b /100=%b}",
               $time, cycles, o_CLK50, o_CLK10, o_CLK1, u_CLK50, u_CLK10, u_CLK1);

      if (cycles >= total_cycles) begin
        $display("--------------------------------------------------");
        $display("Simulation complete after %0d input cycles", cycles);
        $display("Total mismatches: %1d out of %1d samples", errors_total, total_cycles);
        $display("Breakdown: /2=%0d  /10=%0d  /100=%0d", err_50, err_10, err_1);
        $finish;
      end
    end
  end

  initial begin
    #5_000_000;
    $display("TIMEOUT");
    $finish;
  end

endmodule
