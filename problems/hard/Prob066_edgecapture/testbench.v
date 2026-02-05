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

module stimulus_gen (
  input  clk,
  input  tb_match,
  output reg [31:0] in,
  output reg        reset,
  output reg [511:0] wavedrom_title,
  output reg        wavedrom_enable
);
  task wavedrom_start(input [511:0] title = ""); endtask
  task wavedrom_stop; #1; endtask

  initial begin
    in    <= 0;
    reset <= 1;
    @(posedge clk);
    reset <= 1;
    in     = 0;
    @(negedge clk) wavedrom_start("Example");
    repeat(1) @(posedge clk);
    reset = 0;
    @(posedge clk) in = 32'h2;
    repeat(4) @(posedge clk);
    in = 32'he;
    repeat(2) @(posedge clk);
    in = 0;
    @(posedge clk) in = 32'h2;
    repeat(2) @(posedge clk);
    reset = 1;
    @(posedge clk);
    reset = 0; in = 0;
    repeat(3) @(posedge clk);

    @(negedge clk) wavedrom_stop();

    @(negedge clk) wavedrom_start("");
    repeat(2) @(posedge clk);
    in <= 1;
    repeat(2) @(posedge clk);
    in <= 0;
    repeat(2) @(negedge clk);
    in <= 6;
    repeat(1) @(negedge clk);
    in <= 0;
    repeat(2) @(posedge clk);
    in <= 32'h10;
    repeat(2) @(posedge clk);
    reset <= 1;
    repeat(1) @(posedge clk);
    in <= 32'h0;
    repeat(1) @(posedge clk);
    reset <= 0;
    repeat(1) @(posedge clk);
    reset <= 1;
    in <= 32'h20;
    repeat(1) @(posedge clk);
    reset <= 0;
    in <= 32'h00;

    repeat(2) @(posedge clk);
    @(negedge clk) wavedrom_stop();

    repeat(200)
      @(posedge clk, negedge clk) begin
        in    <= $random;
        reset <= !($random & 15);
      end
    $finish;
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

  logic        reset;
  logic [31:0] in;
  logic [31:0] out_ref;
  logic [31:0] out_dut;


  wire tb_match;
  wire tb_mismatch = ~tb_match;
  assign tb_match = ({out_ref} === ({out_ref} ^ {out_dut} ^ {out_ref}));

  initial begin 
    $dumpfile("wave.vcd");
    $dumpvars(1, stim1.clk, tb_mismatch, clk, reset, in, out_ref, out_dut);
  end

  stimulus_gen stim1 (
    .clk            (clk),
    .tb_match       (tb_match),
    .in             (in),
    .reset          (reset),
    .wavedrom_title (wavedrom_title),
    .wavedrom_enable(wavedrom_enable)
  );

  RefModule good1 (
    .clk  (clk),
    .reset(reset),
    .in   (in),
    .out  (out_ref)
  );

  TopModule top_module1 (
    .clk  (clk),
    .reset(reset),
    .in   (in),
    .out  (out_dut)
  );

  always @(posedge clk, negedge clk) begin
    stats1.clocks++;
    $display("Time=%0t | reset=%0b | in=%h | out_ref=%h | out_dut=%h | match=%0b",
             $time, reset, in, out_ref, out_dut, tb_match);
    if (!tb_match) begin
      if (stats1.errors == 0) stats1.errortime = $time;
      stats1.errors++;
    end
    if (out_ref !== (out_ref ^ out_dut ^ out_ref)) begin
      if (stats1.errors_out == 0) stats1.errortime_out = $time;
      stats1.errors_out = stats1.errors_out + 1'b1;
    end
  end

  initial begin
    #1000000;
    $display("TIMEOUT");
    $finish();
  end

  final begin
    if (stats1.errors_out)
      $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "out", stats1.errors_out, stats1.errortime_out);
    else
      $display("Hint: Output '%s' has no mismatches.", "out");

    $display("Total mismatches: %1d out of %1d samples",  stats1.errors, stats1.clocks);
    $display("Simulation finished at %0d ps", $time);
    $display("Mismatches: %1d in %1d samples", stats1.errors, stats1.clocks);
  end
endmodule

module RefModule(
  input  logic        clk,
  input  logic        reset,
  input  logic [31:0] in,
  output logic [31:0] out
);
  unopt_model unopt_model_inst (
    .clk  (clk),
    .reset(reset),
    .in   (in),
    .out  (out)
  );
endmodule

module TopModule(
  input  logic        clk,
  input  logic        reset,
  input  logic [31:0] in,
  output logic [31:0] out
);
  opt_model opt_model_inst (
    .clk  (clk),
    .reset(reset),
    .in   (in),
    .out  (out)
  );
endmodule
