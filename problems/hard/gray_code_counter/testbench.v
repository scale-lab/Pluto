// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
	input clk,
	input start_new,  
	output reg resetn
);

	initial begin
		resetn = 0;
	end

	always @(posedge clk) begin
		if (start_new) begin
			resetn <= 1'b0; 
			@(posedge clk);
			@(posedge clk);  
			resetn <= 1'b1; 
		end
	end
endmodule


module tb();

	reg clk = 0;
	initial forever #5 clk = ~clk; 

	reg rst = 1;
	initial begin
		#12 rst = 0; 
	end

	parameter DATA_WIDTH = 8;
	parameter MAX_WAIT_CYCLES = 50;  
	parameter TOTAL_VECTORS = 10; 

	wire resetn;
	wire [DATA_WIDTH-1:0] out_opt, out_unopt;
	reg start_new = 0;

	integer errors = 0;
	integer test_vector = 0;
	integer wait_cycles = 0;
	integer total_cycles = 0;
	integer sequence_index = 0;

	reg [DATA_WIDTH-1:0] opt_sequence [0:MAX_WAIT_CYCLES-1];
	reg [DATA_WIDTH-1:0] unopt_sequence [0:MAX_WAIT_CYCLES-1];

	localparam IDLE = 2'b00;
	localparam START_VECTOR = 2'b01;
	localparam WAIT_MATCH = 2'b10;
	localparam VECTOR_DONE = 2'b11;

	reg [1:0] state = IDLE;
	reg [1:0] next_state;

	function sequence_match;
		input integer seq_len;
		integer i, j, match_count, best_match;
		integer max_offset;
		begin
			best_match = 0;
			max_offset = (seq_len < 10) ? seq_len : 10;
			
			for (i = 0; i < max_offset; i = i + 1) begin
				match_count = 0;
				for (j = 0; j < seq_len - i; j = j + 1) begin
					if (opt_sequence[j] === unopt_sequence[j + i]) begin
						match_count = match_count + 1;
					end
				end
				if (match_count > best_match) begin
					best_match = match_count;
				end
			end
			
			for (i = 1; i < max_offset; i = i + 1) begin
				match_count = 0;
				for (j = 0; j < seq_len - i; j = j + 1) begin
					if (opt_sequence[j + i] === unopt_sequence[j]) begin
						match_count = match_count + 1;
					end
				end
				if (match_count > best_match) begin
					best_match = match_count;
				end
			end
			
			sequence_match = (best_match >= (seq_len * 4) / 5);
		end
	endfunction

	initial begin 
		$dumpfile("wave.vcd");
		$dumpvars(1, clk, rst, resetn, out_opt, out_unopt, state, test_vector, wait_cycles);
	end

	wire tb_match;
	assign tb_match = (out_opt === out_unopt);

	stimulus_gen stim (
		.clk(clk),
		.start_new(start_new),
		.resetn(resetn)
	);

	opt_model #(.DATA_WIDTH(DATA_WIDTH)) opt (
		.clk(clk),
		.resetn(resetn),
		.out(out_opt)
	);

	unopt_model #(.DATA_WIDTH(DATA_WIDTH)) unopt (
		.clk(clk),
		.resetn(resetn),
		.out(out_unopt)
	);

	always @(*) begin
		next_state = state;
		case (state)
			IDLE: begin
				if (!rst && test_vector < TOTAL_VECTORS) begin
					next_state = START_VECTOR;
				end
			end
			
			START_VECTOR: begin
				next_state = WAIT_MATCH;
			end
			
			WAIT_MATCH: begin
				if (wait_cycles >= MAX_WAIT_CYCLES) begin
					next_state = VECTOR_DONE; 
				end
			end
			
			VECTOR_DONE: begin
				if (test_vector < TOTAL_VECTORS) begin
					next_state = START_VECTOR;
				end else begin
					next_state = IDLE;
				end
			end
		endcase
	end

	always @(posedge clk) begin
		if (rst) begin
			state <= IDLE;
			test_vector <= 0;
			wait_cycles <= 0;
			errors <= 0;
			start_new <= 0;
			total_cycles <= 0;
			sequence_index <= 0;
		end else begin
			state <= next_state;
			total_cycles <= total_cycles + 1;
			
			case (state)
				IDLE: begin
					wait_cycles <= 0;
					start_new <= 0;
					sequence_index <= 0;
				end
				
				START_VECTOR: begin
					start_new <= 1;
					wait_cycles <= 0;
					sequence_index <= 0;
					test_vector <= test_vector + 1;
					$display("Time=%0t | Starting test vector %0d | resetn=%b", 
						$time, test_vector + 1, resetn);
				end
				
				WAIT_MATCH: begin
					start_new <= 0;
					wait_cycles <= wait_cycles + 1;
					
					if (sequence_index < MAX_WAIT_CYCLES) begin
						opt_sequence[sequence_index] <= out_opt;
						unopt_sequence[sequence_index] <= out_unopt;
						sequence_index <= sequence_index + 1;
					end
					
					if (wait_cycles % 5 == 0 || wait_cycles < 10) begin
						$display("Time=%0t | Vector %0d | Cycle %0d | resetn=%b | opt=%h | unopt=%h | match=%b", 
							$time, test_vector, wait_cycles, resetn, out_opt, out_unopt, tb_match);
					end
				end
				
				VECTOR_DONE: begin
					if (sequence_match(sequence_index)) begin
						$display("Time=%0t | Vector %0d | SEQUENCE MATCH found with offset compensation after %0d cycles", 
							$time, test_vector, wait_cycles);
					end else begin
						$display("Time=%0t | Vector %0d | SEQUENCE MISMATCH - sequences don't align after %0d cycles", 
							$time, test_vector, wait_cycles);
						errors <= errors + 1;
						
						$display("OPT sequence:   %h %h %h %h %h %h %h %h %h %h", 
							opt_sequence[0], opt_sequence[1], opt_sequence[2], opt_sequence[3], opt_sequence[4],
							opt_sequence[5], opt_sequence[6], opt_sequence[7], opt_sequence[8], opt_sequence[9]);
						$display("UNOPT sequence: %h %h %h %h %h %h %h %h %h %h", 
							unopt_sequence[0], unopt_sequence[1], unopt_sequence[2], unopt_sequence[3], unopt_sequence[4],
							unopt_sequence[5], unopt_sequence[6], unopt_sequence[7], unopt_sequence[8], unopt_sequence[9]);
					end
					
					if (test_vector >= TOTAL_VECTORS) begin
						$display("=====================================");
						$display("Simulation completed.");
						$display("Total test vectors: %0d", TOTAL_VECTORS);
						$display("Failed vectors (sequence mismatches): %0d", errors);
						$display("Success rate: %0.1f%%", (TOTAL_VECTORS - errors) * 100.0 / TOTAL_VECTORS);
						$display("Total simulation cycles: %0d", total_cycles);
                		$display("Total mismatches: %0d out of %0d samples", errors, TOTAL_VECTORS);
						$display("Simulation finished at %0d ps", $time);
						$display("=====================================");
						$finish;
					end
				end
			endcase
		end
	end

	initial begin
      #10000000  
		$display("GLOBAL TIMEOUT - Simulation took too long");
		$display("Completed %0d out of %0d vectors", test_vector, TOTAL_VECTORS);
		$display("Failed vectors: %0d", errors);
		$finish();
	end

endmodule