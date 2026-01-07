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
  output logic [15:0] scancode, 
  output reg  [511:0] wavedrom_title,
  output reg         wavedrom_enable
);
  task wavedrom_start(input [511:0] title = ""); endtask
  task wavedrom_stop; #1; endtask

  initial begin
    @(negedge clk) wavedrom_start("Recognize arrow keys");
      @(posedge clk) scancode <= 16'h0000;
      @(posedge clk) scancode <= 16'h0001;
      @(posedge clk) scancode <= 16'he075; 
      @(posedge clk) scancode <= 16'he06b; 
      @(posedge clk) scancode <= 16'he06c; 
      @(posedge clk) scancode <= 16'he072; 
      @(posedge clk) scancode <= 16'he074; 
      @(posedge clk) scancode <= 16'he076; 
      @(posedge clk) scancode <= 16'hffff; 
    @(negedge clk) wavedrom_stop();

    repeat(30000) @(posedge clk, negedge clk) begin
      scancode <= $urandom;
    end
    $finish;
  end
endmodule

module tb();

  typedef struct packed {
    int errors;
    int errortime;
    int errors_left;   int errortime_left;
    int errors_down;   int errortime_down;
    int errors_right;  int errortime_right;
    int errors_up;     int errortime_up;
    int clocks;
  } stats_t;

  stats_t stats1;

  wire [511:0] wavedrom_title;
  wire         wavedrom_enable;
  int          wavedrom_hide_after_time;

  reg clk = 0;
  initial forever #5 clk = ~clk;

  logic [15:0] scancode;
  logic left_ref,  left_dut;
  logic down_ref,  down_dut;
  logic right_ref, right_dut;
  logic up_ref,    up_dut;

  wire tb_match;
  wire tb_mismatch = ~tb_match;
  assign tb_match =
    ({left_ref, down_ref, right_ref, up_ref} ===
     ({left_ref, down_ref, right_ref, up_ref} ^
      {left_dut, down_dut, right_dut, up_dut} ^
      {left_ref, down_ref, right_ref, up_ref}));

  initial begin 
    $dumpfile("wave.vcd");
    $dumpvars(1, stim1.clk, tb_mismatch,
                 scancode, left_ref, left_dut, down_ref, down_dut,
                 right_ref, right_dut, up_ref, up_dut);
  end


  stimulus_gen stim1 (
    .clk,
    .*,          
    .scancode
  );

  RefModule good1 (
    .scancode,
    .left (left_ref),
    .down (down_ref),
    .right(right_ref),
    .up   (up_ref)
  );

  TopModule top_module1 (
    .scancode,
    .left (left_dut),
    .down (down_dut),
    .right(right_dut),
    .up   (up_dut)
  );

  always @(posedge clk, negedge clk) begin
    stats1.clocks++;
    if (!tb_match) begin
      if (stats1.errors == 0) stats1.errortime = $time;
      stats1.errors++;
    end
    if (left_ref  !== (left_ref  ^ left_dut  ^ left_ref ))  begin if (stats1.errors_left  == 0) stats1.errortime_left  = $time; stats1.errors_left++;  end
    if (down_ref  !== (down_ref  ^ down_dut  ^ down_ref ))  begin if (stats1.errors_down  == 0) stats1.errortime_down  = $time; stats1.errors_down++;  end
    if (right_ref !== (right_ref ^ right_dut ^ right_ref))  begin if (stats1.errors_right == 0) stats1.errortime_right = $time; stats1.errors_right++; end
    if (up_ref    !== (up_ref    ^ up_dut    ^ up_ref   ))  begin if (stats1.errors_up    == 0) stats1.errortime_up    = $time; stats1.errors_up++;    end
  end

  initial begin
    #1000000;
    $display("TIMEOUT");
    $finish;
  end

  final begin
    if (stats1.errors_left)  $display("Hint: Output '%s' has %0d mismatches. First mismatch at %0d.", "left",  stats1.errors_left,  stats1.errortime_left);  else $display("Hint: Output '%s' has no mismatches.", "left");
    if (stats1.errors_down)  $display("Hint: Output '%s' has %0d mismatches. First mismatch at %0d.", "down",  stats1.errors_down,  stats1.errortime_down);  else $display("Hint: Output '%s' has no mismatches.", "down");
    if (stats1.errors_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch at %0d.", "right", stats1.errors_right, stats1.errortime_right); else $display("Hint: Output '%s' has no mismatches.", "right");
    if (stats1.errors_up)    $display("Hint: Output '%s' has %0d mismatches. First mismatch at %0d.", "up",    stats1.errors_up,    stats1.errortime_up);    else $display("Hint: Output '%s' has no mismatches.", "up");

    $display("Total mismatches: %1d out of %1d samples",  stats1.errors, stats1.clocks);
    $display("Simulation finished at %0d ps", $time);
    $display("Mismatches: %1d in %1d samples", stats1.errors, stats1.clocks);
  end
endmodule

module RefModule(
  input  logic [15:0] scancode,
  output logic        left,
  output logic        down,
  output logic        right,
  output logic        up
);
  unopt_model u_ref (
    .scancode(scancode),
    .left(left), .down(down), .right(right), .up(up)
  );
endmodule

module TopModule(
  input  logic [15:0] scancode,
  output logic        left,
  output logic        down,
  output logic        right,
  output logic        up
);
  opt_model u_dut (
    .scancode(scancode),
    .left(left), .down(down), .right(right), .up(up)
  );
endmodule
