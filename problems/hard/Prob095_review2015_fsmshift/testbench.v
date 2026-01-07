// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// Portions of this code are derived from:
// - VerilogEval (https://github.com/NVlabs/verilog-eval)
//   Copyright (c) 2023-2024 NVIDIA Research Projects, licensed under MIT License
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps
`define OK 12
`define INCORRECT 13

module stimulus_gen (
  input  clk,
  output reg reset
);
  initial begin
    repeat (100) @(negedge clk) begin
      reset <= !($random & 31);
    end
    #1 $finish;
  end
endmodule


module tb();

  typedef struct packed {
    int errors;
    int errortime;
    int errors_shift_ena;
    int errortime_shift_ena;
    int clocks;
  } stats_t;

  stats_t stats1;

  wire [511:0] wavedrom_title;
  wire         wavedrom_enable;
  int          wavedrom_hide_after_time;

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic reset;
  logic shift_ena_ref;
  logic shift_ena_dut;

  wire tb_match;
  wire tb_mismatch = ~tb_match;
  assign tb_match = ({shift_ena_ref} === ({shift_ena_ref} ^ {shift_ena_dut} ^ {shift_ena_ref}));

  initial begin 
    $dumpfile("wave.vcd");
    $dumpvars(1, stim1.clk, tb_mismatch, clk, reset, shift_ena_ref, shift_ena_dut);
  end


  stimulus_gen stim1 (
    .clk   (clk),
    .reset (reset)
  );

  RefModule good1 (
    .clk       (clk),
    .reset     (reset),
    .shift_ena (shift_ena_ref)
  );

  TopModule top_module1 (
    .clk       (clk),
    .reset     (reset),
    .shift_ena (shift_ena_dut)
  );

  always @(posedge clk, negedge clk) begin
    stats1.clocks++;
    if (!tb_match) begin
      if (stats1.errors == 0) stats1.errortime = $time;
      stats1.errors++;
    end
    if (shift_ena_ref !== (shift_ena_ref ^ shift_ena_dut ^ shift_ena_ref)) begin
      if (stats1.errors_shift_ena == 0) stats1.errortime_shift_ena = $time;
      stats1.errors_shift_ena++;
    end
  end

  initial begin
    #1000000;
    $display("TIMEOUT");
    $finish();
  end

  final begin
    if (stats1.errors_shift_ena)
      $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.",
               "shift_ena", stats1.errors_shift_ena, stats1.errortime_shift_ena);
    else
      $display("Hint: Output '%s' has no mismatches.", "shift_ena");

    $display("Total mismatches: %1d out of %1d samples",  stats1.errors, stats1.clocks);
    $display("Simulation finished at %0d ps", $time);
    $display("Mismatches: %1d in %1d samples", stats1.errors, stats1.clocks);
  end

endmodule

module RefModule(
  input  logic clk,
  input  logic reset,
  output logic shift_ena
);
  unopt_model uut_unopt (
    .clk       (clk),
    .reset     (reset),
    .shift_ena (shift_ena)
  );
endmodule

module TopModule(
  input  logic clk,
  input  logic reset,
  output logic shift_ena
);
  opt_model uut_opt (
    .clk       (clk),
    .reset     (reset),
    .shift_ena (shift_ena)
  );
endmodule
