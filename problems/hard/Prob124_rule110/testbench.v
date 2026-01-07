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
	output reg load,
	output reg[511:0] data,
	output reg[511:0] wavedrom_title,
	output reg wavedrom_enable
);

	task wavedrom_start(input[511:0] title = "");
		wavedrom_enable = 1;
		wavedrom_title = title;
	endtask
	
	task wavedrom_stop;
		#1;
		wavedrom_enable = 0;
	endtask	
	
	initial begin
		data <= 0;
		data[0] <= 1'b1;
		load <= 1;
		wavedrom_enable <= 0;
		
		@(posedge clk); wavedrom_start("Load q[511:0] = 1: See Hint.");
		@(posedge clk);
		@(posedge clk);
		load <= 0;
		repeat(10) @(posedge clk);		
		wavedrom_stop();
		
		data <= 0;
		data[256] <= 1'b1;
		load <= 1;
		@(posedge clk);
		@(posedge clk);
		@(posedge clk);
		load <= 0;
		repeat(1000) @(posedge clk) begin
		end
		
		data <= 512'h4df;
		load <= 1;
		@(posedge clk);
		load <= 0;
		repeat(1000) @(posedge clk) begin
		end
		
		data <= $random;
		load <= 1;
		@(posedge clk);
		load <= 0;
		repeat(1000) @(posedge clk) begin
		end
		
		data <= 0;
		load <= 1;
		repeat (20) @(posedge clk);
		@(posedge clk) data <= 2;
		@(posedge clk) data <= 4;
		@(posedge clk) begin
			data <= 9;
			load <= 0;
		end
		@(posedge clk) data <= 12;
		repeat(100) @(posedge clk);
		#1 $finish;
	end
	
endmodule

module testbench;

	typedef struct packed {
		int errors;
		int errortime;
		int errors_q;
		int errortime_q;
		int clocks;
	} stats;
	
	stats stats1;
	
	wire[511:0] wavedrom_title;
	wire wavedrom_enable;
	int wavedrom_hide_after_time;
	
	reg clk = 0;
	initial forever
		#5 clk = ~clk;

	wire load;
	wire [511:0] data;
	wire [511:0] q_opt;
	wire [511:0] q_unopt;

	wire tb_match;		
	wire tb_mismatch = ~tb_match;
	
	initial begin 
		$dumpfile("wave.vcd");
		$dumpvars(1, stim1.clk, tb_mismatch, clk, load, data, q_opt, q_unopt);
	end

	stimulus_gen stim1 (
		.clk(clk),
		.load(load),
		.data(data),
		.wavedrom_title(wavedrom_title),
		.wavedrom_enable(wavedrom_enable)
	);

	opt_model dut_opt (
		.clk(clk),
		.load(load),
		.data(data),
		.q(q_opt)
	);

	unopt_model dut_unopt (
		.clk(clk),
		.load(load),
		.data(data),
		.q(q_unopt)
	);

	bit strobe = 0;
	task wait_for_end_of_timestep;
		repeat(5) begin
			strobe <= !strobe;  
			@(strobe);
		end
	endtask	

	final begin
		if (stats1.errors_q) $display("Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.", "q", stats1.errors_q, stats1.errortime_q);
		else $display("Hint: Output '%s' has no mismatches.", "q");

    $display("Total mismatches: %1d out of %1d samples",  stats1.errors, stats1.clocks);
		$display("Simulation finished at %0d ps", $time);
		$display("Mismatches: %1d in %1d samples", stats1.errors, stats1.clocks);
	end
	
	assign tb_match = ( { q_opt } === ( { q_opt } ^ { q_unopt } ^ { q_opt } ) );
	
	always @(posedge clk, negedge clk) begin
		stats1.clocks++;
		if (!tb_match) begin
			if (stats1.errors == 0) stats1.errortime = $time;
			stats1.errors++;
		end
		if (q_opt !== ( q_opt ^ q_unopt ^ q_opt ))
		begin 
			if (stats1.errors_q == 0) stats1.errortime_q = $time;
			stats1.errors_q = stats1.errors_q + 1'b1; 
		end
	end

	initial begin
		#1000000
		$display("TIMEOUT");
		$finish();
	end

endmodule