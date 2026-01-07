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


module stimulus_gen_areset_x (
  input  clk,
  output reg areset,
  output logic x,
  output reg [511:0] wavedrom_title,
  output reg         wavedrom_enable
);
  task wavedrom_start(input [511:0] title = ""); endtask
  task wavedrom_stop; #1; endtask

  initial begin
    areset <= 1;
    x      <= 0;

    @(negedge clk) wavedrom_start("Async reset + x sweep");
      repeat (2) @(posedge clk);
      areset <= 0;
      @(posedge clk) x <= 0;
      @(posedge clk) x <= 1;
      @(posedge clk) x <= 1;
      @(posedge clk) x <= 0;

      @(negedge clk) areset <= 1;
      @(posedge clk) ;
      @(negedge clk) areset <= 0;

      repeat (4) @(posedge clk) x <= $random;
    @(negedge clk) wavedrom_stop();

    repeat (200) @(posedge clk, negedge clk) begin
      x      <= $random;
      areset <= !($random & 7);
    end
    #1 $finish;
  end
endmodule

module tb_x_async();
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

  logic areset;
  logic x;
  logic z_ref, z_dut;

  wire tb_match;
  wire tb_mismatch = ~tb_match;
  assign tb_match = ({z_ref} === ({z_ref} ^ {z_dut} ^ {z_ref}));

  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(1, stim_x.clk, tb_mismatch, clk, areset, x, z_ref, z_dut);
  end

 
  stimulus_gen_areset_x stim_x (
    .clk            (clk),
    .areset         (areset),
    .x              (x),
    .wavedrom_title (wavedrom_title),
    .wavedrom_enable(wavedrom_enable)
  );

  RefModule_X good1 (
    .clk    (clk),
    .areset (areset),
    .x      (x),
    .z      (z_ref)
  );

  TopModule_X top_module1 (
    .clk    (clk),
    .areset (areset),
    .x      (x),
    .z      (z_dut)
  );

  always @(posedge clk, negedge clk) begin
    stats1.clocks++;
    if (!tb_match) begin
      if (stats1.errors == 0) stats1.errortime = $time;
      stats1.errors++;
    end
    if (z_ref !== (z_ref ^ z_dut ^ z_ref)) begin
      if (stats1.errors_z == 0) stats1.errortime_z = $time;
      stats1.errors_z++;
    end
  end

  initial begin
    #1000000;
    $display("TIMEOUT");
    $finish;
  end

  final begin
    if (stats1.errors_z)
      $display("Hint: Output '%s' has %0d mismatches. First mismatch at %0d.", "z", stats1.errors_z, stats1.errortime_z);
    else
      $display("Hint: Output '%s' has no mismatches.", "z");
    $display("Total mismatches: %1d out of %1d samples",  stats1.errors, stats1.clocks);
    $display("Simulation finished at %0d ps", $time);
    $display("Mismatches: %0d in %0d samples", stats1.errors, stats1.clocks);
  end
endmodule


module RefModule_X(
  input  logic clk,
  input  logic areset,
  input  logic x,
  output logic z
);
  unopt_model UUT_unopt (
    .clk   (clk),
    .areset(areset),
    .x     (x),
    .z     (z)
  );
endmodule

module TopModule_X(
  input  logic clk,
  input  logic areset,
  input  logic x,
  output logic z
);
  opt_model UUT_opt (
    .clk   (clk),
    .areset(areset),
    .x     (x),
    .z     (z)
  );
endmodule
