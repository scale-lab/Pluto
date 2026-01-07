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
  output logic [7:0] in, 
  output reg  [511:0] wavedrom_title,
  output reg         wavedrom_enable
);
  task wavedrom_start(input [511:0] title = ""); endtask
  task wavedrom_stop; #1; endtask

  initial begin
    @(negedge clk) wavedrom_start("Priority encoder");
      @(posedge clk) in <= 8'h01;
      repeat(8) @(posedge clk) in <= in << 1;
      in <= 8'h10;
      repeat(8) @(posedge clk) in <= in + 1;
    @(negedge clk) wavedrom_stop();

    repeat(50) @(posedge clk, negedge clk) begin
      in <= $urandom;
    end
    repeat(260) @(posedge clk, negedge clk) begin
      in <= in + 1;
    end
    $finish;
  end
endmodule

module tb();

  typedef struct packed {
    int errors;
    int errortime;
    int errors_pos;
    int errortime_pos;
    int clocks;
  } stats_t;

  stats_t stats1;

  wire [511:0] wavedrom_title;
  wire         wavedrom_enable;
  int          wavedrom_hide_after_time;

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic [7:0] in;
  logic [2:0] pos_ref;  
  logic [2:0] pos_dut;  


  wire tb_match;
  wire tb_mismatch = ~tb_match;
  assign tb_match = ({pos_ref} === ({pos_ref} ^ {pos_dut} ^ {pos_ref}));


  initial begin 
    $dumpfile("wave.vcd");
    $dumpvars(1, stim1.clk, tb_mismatch, in, pos_ref, pos_dut);
  end

  stimulus_gen stim1 (
    .clk            (clk),
    .in             (in),
    .wavedrom_title (wavedrom_title),
    .wavedrom_enable(wavedrom_enable)
  );

  RefModule good1 (
    .in  (in),
    .pos (pos_ref)
  );

  TopModule top_module1 (
    .in  (in),
    .pos (pos_dut)
  );

  always @(posedge clk, negedge clk) begin
    stats1.clocks++;
    if (!tb_match) begin
      if (stats1.errors == 0) stats1.errortime = $time;
      stats1.errors++;
    end
    if (pos_ref !== (pos_ref ^ pos_dut ^ pos_ref)) begin
      if (stats1.errors_pos == 0) stats1.errortime_pos = $time;
      stats1.errors_pos = stats1.errors_pos + 1'b1;
    end
  end

  initial begin
    #1000000;
    $display("TIMEOUT");
    $finish();
  end

  final begin
    if (stats1.errors_pos)
      $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "pos", stats1.errors_pos, stats1.errortime_pos);
    else
      $display("Hint: Output '%s' has no mismatches.", "pos");

    $display("Total mismatches: %1d out of %1d samples",  stats1.errors, stats1.clocks);
    $display("Simulation finished at %0d ps", $time);
    $display("Mismatches: %1d in %1d samples", stats1.errors, stats1.clocks);
  end

endmodule

module RefModule(
  input  logic [7:0] in,
  output logic [2:0] pos
);
  unopt_model u_model (
    .in  (in),
    .pos (pos)
  );
endmodule

module TopModule(
  input  logic [7:0] in,
  output logic [2:0] pos
);
  opt_model o_model (
    .in  (in),
    .pos (pos)
  );
endmodule
