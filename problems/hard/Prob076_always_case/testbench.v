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
  output logic [2:0] sel, 
  output logic [3:0] data0,
  output logic [3:0] data1,
  output logic [3:0] data2,
  output logic [3:0] data3,
  output logic [3:0] data4,
  output logic [3:0] data5,
  output reg  [511:0] wavedrom_title,
  output reg         wavedrom_enable
);
  task wavedrom_start(input [511:0] title = ""); endtask
  task wavedrom_stop; #1; endtask

  initial begin
    data0 <= 4'ha;
    data1 <= 4'hb;
    data2 <= 4'hc;
    data3 <= 4'hd;
    data4 <= 4'he;
    data5 <= 4'hf;
    sel   <= 3'b111;

    @(negedge clk) wavedrom_start("<b>Sel</b> chooses one of the data inputs");
      repeat(8) @(posedge clk) sel <= sel + 1;
    @(negedge clk) wavedrom_stop();

    repeat(100) @(posedge clk, negedge clk) begin
      {data0, data1, data2, data3} <= $urandom;
      {data4, data5, sel}          <= $urandom;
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

  logic [2:0] sel;
  logic [3:0] data0, data1, data2, data3, data4, data5;
  logic [3:0] out_ref;
  logic [3:0] out_dut;

  wire tb_match;
  wire tb_mismatch = ~tb_match;
  assign tb_match = ({out_ref} === ({out_ref} ^ {out_dut} ^ {out_ref}));

  initial begin 
    $dumpfile("wave.vcd");
    $dumpvars(1, stim1.clk, tb_mismatch,
                 sel, data0, data1, data2, data3, data4, data5,
                 out_ref, out_dut);
  end


  stimulus_gen stim1 (
    .clk            (clk),
    .sel            (sel),
    .data0          (data0),
    .data1          (data1),
    .data2          (data2),
    .data3          (data3),
    .data4          (data4),
    .data5          (data5),
    .wavedrom_title (wavedrom_title),
    .wavedrom_enable(wavedrom_enable)
  );

  RefModule good1 (
    .sel   (sel),
    .data0 (data0),
    .data1 (data1),
    .data2 (data2),
    .data3 (data3),
    .data4 (data4),
    .data5 (data5),
    .out   (out_ref)
  );

  TopModule top_module1 (
    .sel   (sel),
    .data0 (data0),
    .data1 (data1),
    .data2 (data2),
    .data3 (data3),
    .data4 (data4),
    .data5 (data5),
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
  input  logic [2:0] sel,
  input  logic [3:0] data0, data1, data2, data3, data4, data5,
  output logic [3:0] out
);
  unopt_model uut_unopt (
    .sel  (sel),
    .data0(data0),
    .data1(data1),
    .data2(data2),
    .data3(data3),
    .data4(data4),
    .data5(data5),
    .out  (out)
  );
endmodule

module TopModule(
  input  logic [2:0] sel,
  input  logic [3:0] data0, data1, data2, data3, data4, data5,
  output logic [3:0] out
);
  opt_model uut_opt (
    .sel  (sel),
    .data0(data0),
    .data1(data1),
    .data2(data2),
    .data3(data3),
    .data4(data4),
    .data5(data5),
    .out  (out)
  );
endmodule
