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
  output logic x,
  output reg [511:0] wavedrom_title,
  output reg         wavedrom_enable
);
  task wavedrom_start(input [511:0] title = ""); endtask
  task wavedrom_stop; #1; endtask

  initial begin
    x <= 0;
    @(negedge clk) wavedrom_start();
      @(posedge clk) x <= 2'h0;
      @(posedge clk) x <= 2'h0;
      @(posedge clk) x <= 2'h0;
      @(posedge clk) x <= 2'h0;
      @(posedge clk) x <= 2'h1;
      @(posedge clk) x <= 2'h1;
      @(posedge clk) x <= 2'h1;
      @(posedge clk) x <= 2'h1;
    @(negedge clk) wavedrom_stop();

    repeat (100) @(posedge clk, negedge clk)
      x <= $random;

    $finish;
  end
endmodule

module tb();

  typedef struct packed {
    int errors;
    int errortime;
    int errors_z;
    int errortime_z;
    int clocks;
  } stats_t;

  stats_t stats1;

  wire [511:0] wavedrom_title;
  wire         wavedrom_enable;
  int          wavedrom_hide_after_time;

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic x;
  logic z_ref;
  logic z_dut;
  
  wire tb_match;
  wire tb_mismatch = ~tb_match;
  assign tb_match = ({z_ref} === ({z_ref} ^ {z_dut} ^ {z_ref}));


  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(1, stim1.clk, tb_mismatch, clk, x, z_ref, z_dut);
  end


  stimulus_gen stim1 (
    .clk            (clk),
    .x              (x),
    .wavedrom_title (wavedrom_title),
    .wavedrom_enable(wavedrom_enable)
  );

  RefModule good1 (
    .clk (clk),
    .x   (x),
    .z   (z_ref)
  );

  TopModule top_module1 (
    .clk (clk),
    .x   (x),
    .z   (z_dut)
  );

  always @(posedge clk, negedge clk) begin
    stats1.clocks++;
    if (!tb_match) begin
      if (stats1.errors == 0) stats1.errortime = $time;
      stats1.errors++;
    end
    if (z_ref !== (z_ref ^ z_dut ^ z_ref)) begin
      if (stats1.errors_z == 0) stats1.errortime_z = $time;
      stats1.errors_z = stats1.errors_z + 1'b1;
    end
  end

  initial begin
    #1000000;
    $display("TIMEOUT");
    $finish();
  end

  final begin
    if (stats1.errors_z)
      $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "z", stats1.errors_z, stats1.errortime_z);
    else
      $display("Hint: Output '%s' has no mismatches.", "z");

    $display("Total mismatches: %1d out of %1d samples",  stats1.errors, stats1.clocks);
    $display("Simulation finished at %0d ps", $time);
    $display("Mismatches: %1d in %1d samples", stats1.errors, stats1.clocks);
  end

endmodule


module RefModule(
  input  logic clk,
  input  logic x,
  output logic z
);
  unopt_model unopt_inst (
    .clk (clk),
    .x   (x),
    .z   (z)
  );
endmodule

module TopModule(
  input  logic clk,
  input  logic x,
  output logic z
);
  opt_model opt_inst (
    .clk (clk),
    .x   (x),
    .z   (z)
  );
endmodule
