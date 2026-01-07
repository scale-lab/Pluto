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
  output logic [1023:0] in,
  output logic [7:0]    sel
);
  always @(posedge clk, negedge clk) begin
    for (int i = 0; i < 32; i++)
      in[i*32 +: 32] <= $random;
    sel <= $random;
  end

  initial begin
    repeat (1000) @(negedge clk);
    $finish;
  end
endmodule

module tb;

  typedef struct packed {
    int errors;
    int errortime;
    int errors_out;
    int errortime_out;
    int clocks;
  } stats_t;

  stats_t stats1;

  reg clk = 0;
  initial forever #5 clk = ~clk;  

  logic [1023:0] in;
  logic [7:0]    sel;
  logic [3:0]    out_ref;  
  logic [3:0]    out_dut;  

  wire tb_match;
  wire tb_mismatch = ~tb_match;

  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(1, stim1.clk, tb_mismatch, in, sel, out_ref, out_dut);
  end

  stimulus_gen stim1 (
    .clk (clk),
    .in  (in),
    .sel (sel)
  );

  unopt_model u_unopt (
    .in  (in),
    .sel (sel),
    .out (out_ref)
  );

  opt_model u_opt (
    .in  (in),
    .sel (sel),
    .out (out_dut)
  );


  assign tb_match = ({out_ref} === ({out_ref} ^ {out_dut} ^ {out_ref}));

  bit strobe = 0;
  task wait_for_end_of_timestep;
    repeat (5) begin
      strobe <= !strobe;
      @(strobe);
    end
  endtask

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
      $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "out", stats1.errors_out, stats1.errortime_out);
    else
      $display("Hint: Output '%s' has no mismatches.", "out");
   
    $display("Total mismatches: %1d out of %1d samples",  stats1.errors, stats1.clocks);
    $display("Simulation finished at %0d ps", $time);
    $display("Mismatches: %1d in %1d samples", stats1.errors, stats1.clocks);
  end

endmodule
