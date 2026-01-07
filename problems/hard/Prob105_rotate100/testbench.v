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
  output reg        load,
  output reg [1:0]  ena,
  output reg [99:0] data
);
  always @(posedge clk)
    data <= {$random,$random,$random,$random}; 

  initial begin
    load <= 1;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    repeat (4000) @(posedge clk, negedge clk) begin
      load <= !($random & 31);
      ena  <= $random; 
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

  logic        load;
  logic [1:0]  ena;
  logic [99:0] data;
  logic [99:0] q_ref;
  logic [99:0] q_dut;

  wire tb_match;
  wire tb_mismatch = ~tb_match;
  assign tb_match = ({q_ref} === ({q_ref} ^ ({q_dut}) ^ ({q_ref})));


  initial begin 
    $dumpfile("wave.vcd");
    $dumpvars(1, stim1.clk, tb_mismatch, clk, load, ena, data, q_ref, q_dut);
  end


  stimulus_gen stim1 (
    .clk  (clk),
    .load (load),
    .ena  (ena),
    .data (data)
  );

  RefModule good1 (
    .clk  (clk),
    .load (load),
    .ena  (ena),
    .data (data),
    .q    (q_ref)
  );

  TopModule top_module1 (
    .clk  (clk),
    .load (load),
    .ena  (ena),
    .data (data),
    .q    (q_dut)
  );

  always @(posedge clk, negedge clk) begin
    stats1.clocks++;
    if (!tb_match) begin
      if (stats1.errors == 0) stats1.errortime = $time;
      stats1.errors++;
    end
    if (q_ref !== (q_ref ^ q_dut ^ q_ref)) begin
      if (stats1.errors_q == 0) stats1.errortime_q = $time;
      stats1.errors_q++;
    end
  end

  initial begin
    #1000000;
    $display("TIMEOUT");
    $finish;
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
  input  logic        clk,
  input  logic        load,
  input  logic [1:0]  ena,
  input  logic [99:0] data,
  output logic [99:0] q
);
  unopt_model DUT_unopt (
    .clk  (clk),
    .load (load),
    .ena  (ena),
    .data (data),
    .q    (q)
  );
endmodule

module TopModule(
  input  logic        clk,
  input  logic        load,
  input  logic [1:0]  ena,
  input  logic [99:0] data,
  output logic [99:0] q
);
  opt_model DUT_opt (
    .clk  (clk),
    .load (load),
    .ena  (ena),
    .data (data),
    .q    (q)
  );
endmodule
