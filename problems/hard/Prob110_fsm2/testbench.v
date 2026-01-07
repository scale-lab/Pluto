// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// Portions of this code are derived from:
// - VerilogEval (https://github.com/NVlabs/verilog-eval)
//   Copyright (c) 2023-2024 NVIDIA Research Projects, licensed under MIT License
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns / 1ps

module stimulus_gen (
	input clk,
	output logic j, k,
	output logic areset,
	output reg[511:0] wavedrom_title,
	output reg wavedrom_enable,
	input tb_match
);

	reg reset;
	assign areset = reset;
	task reset_test(input async=0);
		bit arfail, srfail, datafail;
	
		@(posedge clk);
		@(posedge clk) reset <= 0;
		repeat(3) @(posedge clk);
	
		@(negedge clk) begin datafail = !tb_match ; reset <= 1; end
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

	task wavedrom_start(input[511:0] title = "");
		wavedrom_enable = 1;
		wavedrom_title = title;
	endtask
	
	task wavedrom_stop;
		#1;
		wavedrom_enable = 0;
	endtask	

	reg [0:11][1:0] d = 24'b000101010010101111111111;
	
	initial begin
		reset <= 1;
		j <= 0;
		k <= 0;
		wavedrom_enable <= 0;
		@(posedge clk);
		reset <= 0;
		j <= 1;
		@(posedge clk);
		j <= 0;
		wavedrom_start("Reset and transitions");
		reset_test(1);
		for (int i=0;i<12;i++)
			@(posedge clk) {k, j} <= d[i];
		wavedrom_stop();
		repeat(200) @(posedge clk, negedge clk) begin
			{j,k} <= $random;
			reset <= !($random & 7);
		end

		#1 $finish;
	end
	
endmodule

module testbench;
  reg clk;
  wire areset;
  wire j;
  wire k;
  wire out_unopt;
  wire out_opt;
  wire[511:0] wavedrom_title;
  wire wavedrom_enable;

  integer errors = 0;
  integer clocks = 0;

  initial begin
    clk = 0;
    forever #5 clk = ~clk; 
  end

  unopt_model uut_unopt (
    .clk(clk),
    .j(j),
    .k(k),
    .areset(areset),
    .out(out_unopt)
  );

  opt_model uut_opt (
    .clk(clk),
    .j(j),
    .k(k),
    .areset(areset),
    .out(out_opt)
  );

  wire tb_match = (out_unopt === out_opt);
  wire tb_mismatch = ~tb_match;

  stimulus_gen stim1 (
    .clk(clk),
    .j(j),
    .k(k),
    .areset(areset),
    .wavedrom_title(wavedrom_title),
    .wavedrom_enable(wavedrom_enable),
    .tb_match(tb_match)
  );

  initial begin 
    $dumpfile("wave.vcd");
    $dumpvars(1, clk, j, k, areset, out_unopt, out_opt, tb_match);
  end

  always @(posedge clk, negedge clk) begin
    clocks++;
    if (!tb_match) begin
      if (errors == 0) begin
        $display("First mismatch at time %0d ps: UNOPT_OUT=%b, OPT_OUT=%b", $time, out_unopt, out_opt);
      end
      errors++;
      $display("Mismatch at time %0d ps: UNOPT_OUT=%b, OPT_OUT=%b", $time, out_unopt, out_opt);
    end
  end

  final begin
    if (errors == 0) begin
      $display("All test cases passed - outputs match perfectly!");
    end else begin
      $display("FAILED: Found %0d mismatches between unoptimized and optimized models", errors);
    end
    
    $display("Simulation completed.");
    $display("Total mismatches: %1d out of %1d samples", errors, clocks);
    $display("Simulation finished at %0d ps", $time);
  end

  initial begin
    #1000000
    $display("TIMEOUT - Simulation too long");
    $finish();
  end

endmodule