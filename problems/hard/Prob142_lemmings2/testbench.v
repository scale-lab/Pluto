// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// Portions of this code are derived from:
// - VerilogEval (https://github.com/NVlabs/verilog-eval)
//   Copyright (c) 2023-2024 NVIDIA Research Projects, licensed under MIT License
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ps/1ps

module stimulus_gen (
	input clk,
	output logic areset,
	output logic bump_left,
	output logic bump_right,
	output logic ground,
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

	initial begin
		reset <= 1'b1;
		{bump_left, bump_right, ground} <= 3'h1;
		wavedrom_enable <= 0;
		
		reset_test(1);
		{bump_right, bump_left} <= 3'h0;
		wavedrom_start("Falling");
		repeat(3) @(posedge clk);
		{bump_right, bump_left, ground} <= 0;
		repeat(3) @(posedge clk);
		{bump_right, bump_left, ground} <= 3;
		repeat(2) @(posedge clk);
		{bump_right, bump_left, ground} <= 0;
		repeat(3) @(posedge clk);
		{bump_right, bump_left, ground} <= 1;
		repeat(2) @(posedge clk);
		wavedrom_stop();
			
		reset <= 1'b1;
		@(posedge clk);
		repeat(400) @(posedge clk, negedge clk) begin
			{bump_right, bump_left} <= $random & $random;
			ground <= |($random & 7);
			reset <= !($random & 31);
		end

		#1 $finish;
	end
	
endmodule

module testbench;

	typedef struct packed {
		int errors;
		int errortime;
		int errors_walk_left;
		int errortime_walk_left;
		int errors_walk_right;
		int errortime_walk_right;
		int errors_aaah;
		int errortime_aaah;
		int clocks;
	} stats;
	
	stats stats1;
	
	wire[511:0] wavedrom_title;
	wire wavedrom_enable;
	int wavedrom_hide_after_time;
	
	reg clk = 0;
	initial forever
		#5 clk = ~clk;

	wire areset;
	wire bump_left;
	wire bump_right;
	wire ground;
	wire walk_left_unopt, walk_right_unopt, aaah_unopt;
	wire walk_left_opt,   walk_right_opt,   aaah_opt;

	wire tb_match;		
	wire tb_mismatch = ~tb_match;
	

	initial begin 
		$dumpfile("wave.vcd");
		$dumpvars(1, stim1.clk, tb_mismatch, clk, areset, bump_left, bump_right, ground, 
		         walk_left_unopt, walk_left_opt, walk_right_unopt, walk_right_opt, aaah_unopt, aaah_opt);
	end


	stimulus_gen stim1 (
		.clk(clk),
		.areset(areset),
		.bump_left(bump_left),
		.bump_right(bump_right),
		.ground(ground),
		.wavedrom_title(wavedrom_title),
		.wavedrom_enable(wavedrom_enable),
		.tb_match(tb_match)
	);

	unopt_model unopt (
		.clk(clk),
		.areset(areset),
		.bump_left(bump_left),
		.bump_right(bump_right),
		.ground(ground),
		.walk_left(walk_left_unopt),
		.walk_right(walk_right_unopt),
		.aaah(aaah_unopt)
	);

	opt_model opt (
		.clk(clk),
		.areset(areset),
		.bump_left(bump_left),
		.bump_right(bump_right),
		.ground(ground),
		.walk_left(walk_left_opt),
		.walk_right(walk_right_opt),
		.aaah(aaah_opt)
	);

	bit strobe = 0;
	task wait_for_end_of_timestep;
		repeat(5) begin
			strobe <= !strobe;
			@(strobe);
		end
	endtask	

	final begin
		if (stats1.errors_walk_left) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "walk_left", stats1.errors_walk_left, stats1.errortime_walk_left);
		else $display("Hint: Output '%s' has no mismatches.", "walk_left");
		if (stats1.errors_walk_right) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "walk_right", stats1.errors_walk_right, stats1.errortime_walk_right);
		else $display("Hint: Output '%s' has no mismatches.", "walk_right");
		if (stats1.errors_aaah) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "aaah", stats1.errors_aaah, stats1.errortime_aaah);
		else $display("Hint: Output '%s' has no mismatches.", "aaah");

    $display("Total mismatches: %1d out of %1d samples",  stats1.errors, stats1.clocks);
		$display("Simulation finished at %0d ps", $time);
		$display("Mismatches: %1d in %1d samples", stats1.errors, stats1.clocks);
	end
	
	assign tb_match = ( { walk_left_opt, walk_right_opt, aaah_opt } === 
	                   ( { walk_left_opt, walk_right_opt, aaah_opt } ^ 
	                     { walk_left_unopt, walk_right_unopt, aaah_unopt } ^ 
	                     { walk_left_opt, walk_right_opt, aaah_opt } ) );
	
	always @(posedge clk, negedge clk) begin
		stats1.clocks++;
		if (!tb_match) begin
			if (stats1.errors == 0) stats1.errortime = $time;
			stats1.errors++;
		end
		if (walk_left_opt !== ( walk_left_opt ^ walk_left_unopt ^ walk_left_opt ))
		begin 
			if (stats1.errors_walk_left == 0) stats1.errortime_walk_left = $time;
			stats1.errors_walk_left = stats1.errors_walk_left + 1'b1; 
		end
		if (walk_right_opt !== ( walk_right_opt ^ walk_right_unopt ^ walk_right_opt ))
		begin 
			if (stats1.errors_walk_right == 0) stats1.errortime_walk_right = $time;
			stats1.errors_walk_right = stats1.errors_walk_right + 1'b1; 
		end
		if (aaah_opt !== ( aaah_opt ^ aaah_unopt ^ aaah_opt ))
		begin 
			if (stats1.errors_aaah == 0) stats1.errortime_aaah = $time;
			stats1.errors_aaah = stats1.errors_aaah + 1'b1; 
		end
	end

	initial begin
		#1000000
		$display("TIMEOUT");
		$finish();
	end

endmodule