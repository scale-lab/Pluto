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
	output logic resetn,
	output logic x, y
);
	initial begin
		resetn = 0;
		x = 0;
		y = 0;
		@(posedge clk);
		@(posedge clk);
		resetn = 1;
		repeat(500) @(negedge clk) begin
			resetn <= ($random & 31) != 0;
			{x,y} <= $random;
		end
		
		#1 $finish;
	end
	
endmodule

module tb_TopModule;

	typedef struct packed {
		int errors;
		int errortime;
		int errors_f;
		int errortime_f;
		int errors_g;
		int errortime_g;
		int clocks;
	} stats;
	
	stats stats1;
	
	wire[511:0] wavedrom_title;
	wire wavedrom_enable;
	int wavedrom_hide_after_time;
	
	reg clk = 0;
	initial forever
		#5 clk = ~clk;

	wire resetn;
	wire x;
	wire y;
	wire f_opt, g_opt;
	wire f_unopt, g_unopt;

	wire tb_match;		
	wire tb_mismatch = ~tb_match;
	
  
	initial begin 
		$dumpfile("wave.vcd");
		$dumpvars(1, stim1.clk, tb_mismatch, clk, resetn, x, y, f_opt, g_opt, f_unopt, g_unopt);
	end


	stimulus_gen stim1 (
		.clk(clk),
		.resetn(resetn),
		.x(x),
		.y(y)
	);

	opt_model dut_opt (
		.clk(clk),
		.resetn(resetn),
		.x(x),
		.y(y),
		.f(f_opt),
		.g(g_opt)
	);

	unopt_model dut_unopt (
		.clk(clk),
		.resetn(resetn),
		.x(x),
		.y(y),
		.f(f_unopt),
		.g(g_unopt)
	);

	bit strobe = 0;
	task wait_for_end_of_timestep;
		repeat(5) begin
			strobe <= !strobe; 
			@(strobe);
		end
	endtask	

	final begin
		if (stats1.errors_f) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "f", stats1.errors_f, stats1.errortime_f);
		else $display("Hint: Output '%s' has no mismatches.", "f");
		if (stats1.errors_g) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "g", stats1.errors_g, stats1.errortime_g);
		else $display("Hint: Output '%s' has no mismatches.", "g");

    $display("Total mismatches: %1d out of %1d samples",  stats1.errors, stats1.clocks);
		$display("Simulation finished at %0d ps", $time);
		$display("Mismatches: %1d in %1d samples", stats1.errors, stats1.clocks);
	end
	
	assign tb_match = ( { f_opt, g_opt } === ( { f_opt, g_opt } ^ { f_unopt, g_unopt } ^ { f_opt, g_opt } ) );
	
	always @(posedge clk, negedge clk) begin
		stats1.clocks++;
		if (!tb_match) begin
			if (stats1.errors == 0) stats1.errortime = $time;
			stats1.errors++;
		end
		if (f_opt !== ( f_opt ^ f_unopt ^ f_opt ))
		begin 
			if (stats1.errors_f == 0) stats1.errortime_f = $time;
			stats1.errors_f = stats1.errors_f + 1'b1; 
		end
		if (g_opt !== ( g_opt ^ g_unopt ^ g_opt ))
		begin 
			if (stats1.errors_g == 0) stats1.errortime_g = $time;
			stats1.errors_g = stats1.errors_g + 1'b1; 
		end
	end

	initial begin
		#1000000
		$display("TIMEOUT");
		$finish();
	end

endmodule