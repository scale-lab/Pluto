// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps 

module stimulus_gen #(parameter WIDTH=8) (
	input clk,
	output reg [WIDTH-1:0] a,
	output reg [WIDTH-1:0] b
);

	initial begin
		a = 0;
		b = 0;
	end

	always @(posedge clk) begin
		a <= $random;
		b <= $random;
	end
	
endmodule

module tb();

	reg clk = 0;
	initial forever #5 clk = ~clk; 

	parameter WIDTH = 32;
	
	wire [WIDTH-1:0] a, b;
	wire [WIDTH-1:0] sum_opt, sum_unopt;
	wire cout_opt, cout_unopt;

	integer errors = 0;
	integer errortime = 0;
	integer clocks = 0;
	integer total_cycles = 200;

	initial begin 
		$dumpfile("wave.vcd");
		$dumpvars(1, clk, a, b, sum_opt, sum_unopt, cout_opt, cout_unopt);
	end

	wire tb_match;
	assign tb_match = (sum_opt === sum_unopt) && (cout_opt === cout_unopt);

	stimulus_gen #(WIDTH) stim1 (
		.clk(clk),
		.a(a),
		.b(b)
	);

	opt_model #(WIDTH) opt_model (
		.a(a),
		.b(b),
		.sum(sum_opt),
		.cout(cout_opt)
	);

	unopt_model #(WIDTH) unopt_model (
		.a(a),
		.b(b),
		.sum(sum_unopt),
		.cout(cout_unopt)
	);

	always @(posedge clk) begin
		clocks = clocks + 1;
		if (!tb_match) begin
			if (errors == 0) errortime = $time;
			errors = errors + 1;
		end

        $display("Time=%0t | Cycle=%0d | a=%h | b=%h | opt_sum=%h | unopt_sum=%h | match=%b",
			$time, clocks, a, b, sum_opt, sum_unopt, tb_match);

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