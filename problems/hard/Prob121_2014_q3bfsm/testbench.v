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
	output logic reset,
	output logic x
);
	initial begin
		reset = 1;
		x = 0;
		@(posedge clk);
		@(posedge clk);
		reset = 0;
		@(posedge clk);
		@(posedge clk);
		
		repeat(500) @(negedge clk) begin
			reset <= !($random & 63);
			x <= $random;
		end
		
		#1 $finish;
	end
	
endmodule

module tb_TopModule;

	typedef struct packed {
		int errors;
		int errortime;
		int errors_z;
		int errortime_z;
		int clocks;
	} stats;
	
	stats stats1;
	
	wire[511:0] wavedrom_title;
	wire wavedrom_enable;
	int wavedrom_hide_after_time;
	
	reg clk = 0;
	initial forever
		#5 clk = ~clk;

	wire reset;
	wire x;
	wire z_opt;
	wire z_unopt;

	wire tb_match;	
	wire tb_mismatch = ~tb_match;
	

	initial begin 
		$dumpfile("wave.vcd");
		$dumpvars(1, stim1.clk, tb_mismatch, clk, reset, x, z_opt, z_unopt);
	end


	stimulus_gen stim1 (
		.clk(clk),
		.reset(reset),
		.x(x)
	);

	opt_model uut_opt (
		.clk(clk),
		.reset(reset),
		.x(x),
		.z(z_opt)
	);

	unopt_model uut_unopt (
		.clk(clk),
		.reset(reset),
		.x(x),
		.z(z_unopt)
	);

	bit strobe = 0;
	task wait_for_end_of_timestep;
		repeat(5) begin
			strobe <= !strobe;  
			@(strobe);
		end
	endtask	

	final begin
		if (stats1.errors_z) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "z", stats1.errors_z, stats1.errortime_z);
		else $display("Hint: Output '%s' has no mismatches.", "z");

    $display("Total mismatches: %1d out of %1d samples",  stats1.errors, stats1.clocks);
		$display("Simulation finished at %0d ps", $time);
		$display("Mismatches: %1d in %1d samples", stats1.errors, stats1.clocks);
	end
	
	assign tb_match = ( { z_opt } === ( { z_opt } ^ { z_unopt } ^ { z_opt } ) );
	
	always @(posedge clk, negedge clk) begin
		stats1.clocks++;
		if (!tb_match) begin
			if (stats1.errors == 0) stats1.errortime = $time;
			stats1.errors++;
		end
		if (z_opt !== ( z_opt ^ z_unopt ^ z_opt ))
		begin 
			if (stats1.errors_z == 0) stats1.errortime_z = $time;
			stats1.errors_z = stats1.errors_z + 1'b1; 
		end
	end

	initial begin
		#1000000
		$display("TIMEOUT");
		$finish();
	end

endmodule