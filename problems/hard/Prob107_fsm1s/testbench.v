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
  output logic in,
  output logic reset,
  output reg [511:0] wavedrom_title,
  output reg         wavedrom_enable,
  input  tb_match
);
  task reset_test(input async=0);
    bit arfail, srfail, datafail;
    @(posedge clk);
    @(posedge clk) reset <= 0;
    repeat(3) @(posedge clk);

    @(negedge clk) begin datafail = !tb_match; reset <= 1; end
    @(posedge clk) arfail = !tb_match;
    @(posedge clk) begin
      srfail = !tb_match;
      reset <= 0;
    end
    if (srfail)
      $display("Hint: Your reset doesn't seem to be working.");
    else if (arfail && (async || !datafail))
      $display("Hint: Your reset should be %0s, but doesn't appear to be.", async ? "asynchronous" : "synchronous");
  endtask

  task wavedrom_start(input [511:0] title = ""); endtask
  task wavedrom_stop; #1; endtask

  initial begin
    reset <= 1;
    in    <= 0;
    @(posedge clk);
    @(posedge clk) begin reset <= 0; in <= 0; end
    @(posedge clk) in <= 1;
    wavedrom_start();
      reset_test(0);
      @(posedge clk) in <= 0;
      @(posedge clk) in <= 0;
      @(posedge clk) in <= 0;
      @(posedge clk) in <= 1;
      @(posedge clk) in <= 1;
    @(negedge clk);
    wavedrom_stop();

    repeat (200) @(posedge clk, negedge clk) begin
      in    <= $random;
      reset <= !($random & 7);
    end
    #1 $finish;
  end
endmodule

module tb();

  typedef struct packed {
    int errors;
    int errortime;
    int errors_out;
    int errortime_out;
    int clocks;
  } stats_t;

  stats_t stats1;

  wire [511:0] wavedrom_title;
  wire         wavedrom_enable;
  int          wavedrom_hide_after_time;

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic in;
  logic reset;
  logic out_ref;
  logic out_dut;

  wire tb_match;
  wire tb_mismatch = ~tb_match;
  assign tb_match = ({out_ref} === ({out_ref} ^ {out_dut} ^ {out_ref}));


  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(1, stim1.clk, tb_mismatch, clk, in, reset, out_ref, out_dut);
  end


  stimulus_gen stim1 (
    .clk,
    .*,       
    .in,
    .reset
  );

  RefModule good1 (
    .clk   (clk),
    .in    (in),
    .reset (reset),
    .out   (out_ref)
  );

  TopModule top_module1 (
    .clk   (clk),
    .in    (in),
    .reset (reset),
    .out   (out_dut)
  );

  always @(posedge clk, negedge clk) begin
    stats1.clocks++;
    if (!tb_match) begin
      if (stats1.errors == 0) stats1.errortime = $time;
      stats1.errors++;
    end
    if (out_ref !== (out_ref ^ out_dut ^ out_ref)) begin
      if (stats1.errors_out == 0) stats1.errortime_out = $time;
      stats1.errors_out++;
    end
  end

  initial begin
    #1000000;
    $display("TIMEOUT");
    $finish;
  end

  final begin
    if (stats1.errors_out)
      $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.",
               "out", stats1.errors_out, stats1.errortime_out);
    else
      $display("Hint: Output '%s' has no mismatches.", "out");

    $display("Total mismatches: %1d out of %1d samples",  stats1.errors, stats1.clocks);
    $display("Simulation finished at %0d ps", $time);
    $display("Mismatches: %1d in %1d samples", stats1.errors, stats1.clocks);
  end
endmodule


module RefModule(
  input  logic clk,
  input  logic in,
  input  logic reset,
  output logic out
);
  unopt_model UUT_unopt (
    .clk  (clk),
    .in   (in),
    .reset(reset),
    .out  (out)
  );
endmodule

module TopModule(
  input  logic clk,
  input  logic in,
  input  logic reset,
  output logic out
);
  opt_model UUT_opt (
    .clk  (clk),
    .in   (in),
    .reset(reset),
    .out  (out)
  );
endmodule
