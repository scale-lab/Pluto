// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps 

module stimulus_gen (
	input clk,
	output reg [31:0] a,
	output reg [31:0] b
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

	wire [31:0] a, b;
	wire [31:0] a_plus_b_opt, a_minus_b_opt, not_a_opt, a_and_b_opt, a_or_b_opt, a_xor_b_opt;
	wire [31:0] a_plus_b_unopt, a_minus_b_unopt, not_a_unopt, a_and_b_unopt, a_or_b_unopt, a_xor_b_unopt;

	integer errors = 0;
	integer errortime = 0;
	integer clocks = 0;
	integer total_cycles = 200;

	initial begin 
		$dumpfile("wave.vcd");
		$dumpvars(1, clk, a, b, a_plus_b_opt, a_minus_b_opt, not_a_opt, a_and_b_opt, a_or_b_opt, a_xor_b_opt);
	end

	wire tb_match;
	assign tb_match = ( {a_plus_b_opt, a_minus_b_opt, not_a_opt, a_and_b_opt, a_or_b_opt, a_xor_b_opt} ===
			  {a_plus_b_unopt, a_minus_b_unopt, not_a_unopt, a_and_b_unopt, a_or_b_unopt, a_xor_b_unopt} );

	stimulus_gen stim1 (
		.clk(clk),
		.a(a),
		.b(b)
	);

	opt_model opt_model (
		.a(a),
		.b(b),
		.a_plus_b(a_plus_b_opt),
		.a_minus_b(a_minus_b_opt),
		.not_a(not_a_opt),
		.a_and_b(a_and_b_opt),
		.a_or_b(a_or_b_opt),
		.a_xor_b(a_xor_b_opt)
	);

	unopt_model unopt_model (
		.a(a),
		.b(b),
		.a_plus_b(a_plus_b_unopt),
		.a_minus_b(a_minus_b_unopt),
		.not_a(not_a_unopt),
		.a_and_b(a_and_b_unopt),
		.a_or_b(a_or_b_unopt),
		.a_xor_b(a_xor_b_unopt)
	);

	always @(posedge clk) begin
		clocks = clocks + 1;
		if (!tb_match) begin
			if (errors == 0) errortime = $time;
			errors = errors + 1;
		end
        $display("Time=%0t | Cycle=%0d | a=%8h b=%8h",
                 $time, clocks, a, b);
        $display(" opt: plus=%8h minus=%8h not_a=%8h and=%8h or=%8h xor=%8h",
                 a_plus_b_opt, a_minus_b_opt, not_a_opt, a_and_b_opt, a_or_b_opt, a_xor_b_opt);
        $display("unpt: plus=%8h minus=%8h not_a=%8h and=%8h or=%8h xor=%8h",
                 a_plus_b_unopt, a_minus_b_unopt, not_a_unopt, a_and_b_unopt, a_or_b_unopt, a_xor_b_unopt);
        $display(" match=%b", tb_match);
        $display("------------------------------");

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