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
  output reg shift_ena, count_ena, data,
  output reg [511:0] wavedrom_title,
  output reg         wavedrom_enable
);
  task wavedrom_start(input [511:0] title = ""); endtask
  task wavedrom_stop; #1; endtask

  initial begin
    data <= 0;
    shift_ena <= 1;
    count_ena <= 0;
    repeat(5) @(posedge clk);

    data <= 1;
    shift_ena <= 0;
    count_ena <= 0;
    @(posedge clk);
    wavedrom_start("Shift mode");
    @(posedge clk) shift_ena <= 1;
    repeat(2) @(posedge clk) shift_ena <= 0;
    @(posedge clk) shift_ena <= 1;
    repeat(4) @(posedge clk);
    @(posedge clk) data <= 0;
    repeat(4) @(posedge clk);
    wavedrom_stop();

    data <= 1;
    shift_ena <= 1;
    repeat(4) @(posedge clk);
    shift_ena <= 0;
    wavedrom_start("Count mode");
    @(posedge clk) count_ena <= 1;
    repeat(2) @(posedge clk) count_ena <= 0;
    @(posedge clk) count_ena <= 1;
    repeat(4) @(posedge clk);
    @(posedge clk) data <= 0;
    repeat(4) @(posedge clk);
    wavedrom_stop();

    repeat(2000) @(posedge clk, negedge clk) begin
      {shift_ena, count_ena} <= $unsigned($random) % 3; 
      data <= $random;
    end
    #1 $finish;
  end
endmodule

module tb();

  typedef struct packed {
    int errors;
    int errortime;
    int errors_q;
    int errortime_q;
    int clocks;
  } stats_t;

  stats_t stats1;

  wire [511:0] wavedrom_title;
  wire         wavedrom_enable;
  int          wavedrom_hide_after_time;

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic shift_ena;
  logic count_ena;
  logic data;
  logic [3:0] q_ref;
  logic [3:0] q_dut;


  wire tb_match;
  wire tb_mismatch = ~tb_match;
  assign tb_match = ({q_ref} === ({q_ref} ^ {q_dut} ^ {q_ref}));


  initial begin 
    $dumpfile("wave.vcd");
    $dumpvars(1, stim1.clk, tb_mismatch, clk, shift_ena, count_ena, data, q_ref, q_dut);
  end

  stimulus_gen stim1 (
    .clk,
    .*,         
    .shift_ena,
    .count_ena,
    .data
  );

  RefModule good1 (
    .clk,
    .shift_ena,
    .count_ena,
    .data,
    .q(q_ref)
  );

  TopModule top_module1 (
    .clk,
    .shift_ena,
    .count_ena,
    .data,
    .q(q_dut)
  );

  always @(posedge clk, negedge clk) begin
    stats1.clocks++;
    if (!tb_match) begin
      if (stats1.errors == 0) stats1.errortime = $time;
      stats1.errors++;
    end
    if (q_ref !== (q_ref ^ q_dut ^ q_ref)) begin
      if (stats1.errors_q == 0) stats1.errortime_q = $time;
      stats1.errors_q = stats1.errors_q + 1'b1;
    end
  end

  initial begin
    #1000000;
    $display("TIMEOUT");
    $finish();
  end

  final begin
    if (stats1.errors_q)
      $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "q", stats1.errors_q, stats1.errortime_q);
    else
      $display("Hint: Output '%s' has no mismatches.", "q");

    $display("Total mismatches: %1d out of %1d samples",  stats1.errors, stats1.clocks);
    $display("Simulation finished at %0d ps", $time);
    $display("Mismatches: %1d in %1d samples", stats1.errors, stats1.clocks);
  end

endmodule

module RefModule(
  input  logic       clk,
  input  logic       shift_ena,
  input  logic       count_ena,
  input  logic       data,
  output logic [3:0] q
);
  unopt_model UUT_unopt (
    .clk       (clk),
    .shift_ena (shift_ena),
    .count_ena (count_ena),
    .data      (data),
    .q         (q)
  );
endmodule

module TopModule(
  input  logic       clk,
  input  logic       shift_ena,
  input  logic       count_ena,
  input  logic       data,
  output logic [3:0] q
);
  opt_model UUT_opt (
    .clk       (clk),
    .shift_ena (shift_ena),
    .count_ena (count_ena),
    .data      (data),
    .q         (q)
  );
endmodule
