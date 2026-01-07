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
	output reg ena,
	output reg[1:0] amount,
	output reg[63:0] data,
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
		load <= 1;
		ena <= 0;
		data <= 'x;
		amount <= 0;
		wavedrom_enable <= 0;
		
		@(posedge clk) data <= 64'h000100;
		wavedrom_start("Shifting");
			@(posedge clk) load <= 0; ena <= 1;
							amount <= 2;
			@(posedge clk) amount <= 2;
			@(posedge clk) amount <= 2;
			@(posedge clk) amount <= 1;
			@(posedge clk) amount <= 1;
			@(posedge clk) amount <= 0;
			@(posedge clk) amount <= 0;
			@(posedge clk) amount <= 3;
			@(posedge clk) amount <= 3;
			@(posedge clk) amount <= 2;
			@(posedge clk) amount <= 2;
			@(negedge clk);
		wavedrom_stop();
		
		@(posedge clk); load <= 1; data <= 64'hx;
		@(posedge clk); load <= 1; data <= 64'h80000000_00000000;
		wavedrom_start("Arithmetic right shift");
			@(posedge clk) load <= 0; ena <= 1;
							amount <= 2;
			@(posedge clk) amount <= 2;
			@(posedge clk) amount <= 2;
			@(posedge clk) amount <= 2;
			@(posedge clk) amount <= 2;
			@(negedge clk);
		wavedrom_stop();

		@(posedge clk);
		@(posedge clk);
		
		repeat(4000) @(posedge clk, negedge clk) begin
			load <= !($random & 31);
			ena <= |($random & 15);
			amount <= $random;
			data <= {$random,$random};
		end
		#1 $finish;
	end
	
endmodule

module tb_TopModule;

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
	wire ena;
	wire [1:0] amount;
	wire [63:0] data;
	wire [63:0] q_unopt;
	wire [63:0] q_opt;

	wire tb_match;		
	wire tb_mismatch = ~tb_match;
	
	initial begin 
		$dumpfile("wave.vcd");
		$dumpvars(1, stim1.clk, tb_mismatch, clk, load, ena, amount, data, q_unopt, q_opt);
	end


	stimulus_gen stim1 (
		.clk(clk),
		.load(load),
		.ena(ena),
		.amount(amount),
		.data(data),
		.wavedrom_title(wavedrom_title),
		.wavedrom_enable(wavedrom_enable)
	);

	opt_model opt_model_inst (
		.clk(clk),
		.load(load),
		.ena(ena),
		.amount(amount),
		.data(data),
		.q(q_opt)
	);

	unopt_model unopt_model_inst (
		.clk(clk),
		.load(load),
		.ena(ena),
		.amount(amount),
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
	
	assign tb_match = ( { q_unopt } === ( { q_unopt } ^ { q_opt } ^ { q_unopt } ) );
	
	always @(posedge clk, negedge clk) begin
		stats1.clocks++;
		if (!tb_match) begin
			if (stats1.errors == 0) stats1.errortime = $time;
			stats1.errors++;
		end
		if (q_unopt !== ( q_unopt ^ q_opt ^ q_unopt ))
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