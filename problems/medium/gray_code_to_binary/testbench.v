// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps 

module stimulus_gen (
	input clk,
	output reg [15:0] gray
);

	initial begin
		gray = 0;
	end

	always @(posedge clk) begin
		gray <= $random;
	end
	
endmodule

module tb();

	reg clk = 0;
	initial forever #5 clk = ~clk; 

	wire [15:0] gray;
	wire [15:0] bin_opt, bin_unopt;

	integer errors = 0;
	integer errortime = 0;
	integer clocks = 0;
	integer total_cycles = 200;

	initial begin 
		$dumpfile("wave.vcd");
		$dumpvars(1, clk, gray, bin_opt, bin_unopt);
	end

	wire tb_match;
	assign tb_match = (bin_opt === bin_unopt);

	stimulus_gen stim1 (
		.clk(clk),
		.gray(gray)
	);

	opt_model #(16) opt_model (
		.gray(gray),
		.bin(bin_opt)
	);

	unopt_model #(16) unopt_model (
		.gray(gray),
		.bin(bin_unopt)
	);

	always @(posedge clk) begin
		clocks = clocks + 1;
		if (!tb_match) begin
			if (errors == 0) errortime = $time;
			errors = errors + 1;
		end

        $display("Time=%0t | Cycle=%0d | gray=%h | opt=%h | unopt=%h | match=%b",
			$time, clocks, gray, bin_opt, bin_unopt, tb_match);

		if (clocks >= total_cycles) begin
			$display("Simulation completed.");
			$display("Total mismatches: %1d out of %1d samples", errors, clocks);
			$display("Simulation finished at %0d ps", $time);
			$finish;
		end
	end

	initial begin
		#1000000
		$display("TIMEOUT");
		$finish();
	end

endmodule
