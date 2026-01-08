// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module tb;

  reg clk = 0;
  initial forever #5 clk = ~clk; 

  localparam integer NUM_DIV               = 5;  
  localparam integer WARMUP_CYCLES         = 2*NUM_DIV; 
  localparam integer SIM_CYCLES_MAX        = 2000;  
  localparam integer PERIOD_SAMPLES_TARGET = 12;  
  localparam integer TOL                   = 0;     

  reg rst_n = 0;
  initial begin
    repeat (12) @(posedge clk);
    rst_n = 1;
  end

  wire clk_div_opt, clk_div_unopt;

  opt_model   #(.NUM_DIV(NUM_DIV)) u_opt   (.clk(clk), .rst_n(rst_n), .clk_div(clk_div_opt));
  unopt_model #(.NUM_DIV(NUM_DIV)) u_unopt (.clk(clk), .rst_n(rst_n), .clk_div(clk_div_unopt));

  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb);
  end

  integer cycle = 0;

  reg prev_opt   = 0;
  reg prev_unopt = 0;
  reg curr_opt   = 0;
  reg curr_unopt = 0;

  integer last_edge_cycle_opt   = -1;
  integer last_edge_cycle_unopt = -1;

  integer periods_seen_opt   = 0;
  integer periods_seen_unopt = 0;

  integer bad_opt   = 0;
  integer bad_unopt = 0;

  integer opt_edges   = 0;
  integer unopt_edges = 0;

  integer clocks   = 0;   
  integer errors   = 0;  
  wire    tb_match = (clk_div_opt === clk_div_unopt);
  integer per; 

  always @(posedge clk) begin
    if (rst_n) begin
      cycle  <= cycle + 1;
      clocks <= clocks + 1;
    end

    curr_opt   <= clk_div_opt;
    curr_unopt <= clk_div_unopt;

    if (rst_n && !tb_match) begin
      errors <= errors + 1;
    end

    if (rst_n && prev_opt==0 && curr_opt==1) begin
      opt_edges <= opt_edges + 1;

      if (cycle > WARMUP_CYCLES) begin
        if (last_edge_cycle_opt >= 0) begin
          per = cycle - last_edge_cycle_opt;
          if ( (per < NUM_DIV - TOL) || (per > NUM_DIV + TOL) ) begin
            bad_opt <= bad_opt + 1;
            $display("OPT period mismatch @time=%0t cyc=%0d : per=%0d (expect %0d±%0d)",
                      $time, cycle, per, NUM_DIV, TOL);
          end
          periods_seen_opt <= periods_seen_opt + 1;
        end
      end
      last_edge_cycle_opt <= cycle;
    end

    if (rst_n && prev_unopt==0 && curr_unopt==1) begin
      unopt_edges <= unopt_edges + 1;

      if (cycle > WARMUP_CYCLES) begin
        if (last_edge_cycle_unopt >= 0) begin
           per = cycle - last_edge_cycle_unopt;
          if ( (per < NUM_DIV - TOL) || (per > NUM_DIV + TOL) ) begin
            bad_unopt <= bad_unopt + 1;
            $display("UNOPT period mismatch @time=%0t cyc=%0d : per=%0d (expect %0d±%0d)",
                      $time, cycle, per, NUM_DIV, TOL);
          end
          periods_seen_unopt <= periods_seen_unopt + 1;
        end
      end
      last_edge_cycle_unopt <= cycle;
    end

    prev_opt   <= curr_opt;
    prev_unopt <= curr_unopt;

    if ( (periods_seen_opt >= PERIOD_SAMPLES_TARGET) &&
         (periods_seen_unopt >= PERIOD_SAMPLES_TARGET) ) begin
      $display("=====================================");
      $display("Measured %0d periods per DUT (pos/pos sampling)", PERIOD_SAMPLES_TARGET);
      $display("Expected period: %0d cycles", NUM_DIV);
      $display("OPT  : bad=%0d (edges=%0d)", bad_opt,   opt_edges);
      $display("UNOPT: bad=%0d (edges=%0d)", bad_unopt, unopt_edges);
      $display("Result: %s",
               ((bad_opt==0 && bad_unopt==0) ? "PASS (matching frequency)" : "CHECK (see mismatches above)"));
      $display("Total mismatches: %0d out of %0d samples", bad_opt, clocks);
      $display("Finished at %0t (cycle=%0d)", $time, cycle);
      $display("=====================================");
      $finish;
    end

    if (cycle >= SIM_CYCLES_MAX) begin
      $display("TIMEOUT at %0t (cycle=%0d). Collected OPT=%0d UNOPT=%0d periods.",
               $time, cycle, periods_seen_opt, periods_seen_unopt);
      $display("Total mismatches: %0d out of %0d samples", errors, clocks);
      $finish;
    end
  end

  final begin
    $display("Simulation completed.");
    $display("Total mismatches: %0d out of %0d samples", errors, clocks);
    $display("Simulation finished at %0d ps", $time);
  end
  
endmodule
