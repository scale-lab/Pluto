// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input clk,
    input rst_n,
    input load_new, 
    output reg enable,
    output reg signed [3:0] in_0_0, in_0_1, in_0_2, in_0_3,
    output reg signed [3:0] in_1_0, in_1_1, in_1_2, in_1_3
);

    initial begin
        enable = 0;
        in_0_0 = 0; in_0_1 = 0; in_0_2 = 0; in_0_3 = 0;
        in_1_0 = 0; in_1_1 = 0; in_1_2 = 0; in_1_3 = 0;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            enable <= 0;
            in_0_0 <= 0; in_0_1 <= 0; in_0_2 <= 0; in_0_3 <= 0;
            in_1_0 <= 0; in_1_1 <= 0; in_1_2 <= 0; in_1_3 <= 0;
        end else if (load_new) begin
            enable <= $random % 2; 
            in_0_0 <= $random; in_0_1 <= $random; in_0_2 <= $random; in_0_3 <= $random;
            in_1_0 <= $random; in_1_1 <= $random; in_1_2 <= $random; in_1_3 <= $random;
        end
    end
    
endmodule

module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk;

    reg rst_n = 0;
    initial begin
        #20 rst_n = 1; 
    end

    parameter MAX_WAIT_CYCLES = 50;  
    parameter TOTAL_VECTORS = 200; 

    wire enable;
    wire signed [3:0] in_0_0, in_0_1, in_0_2, in_0_3;
    wire signed [3:0] in_1_0, in_1_1, in_1_2, in_1_3;
    wire signed [31:0] out_opt, out_unopt;
    reg load_new = 0;

    integer errors = 0;
    integer test_vector = 0;
    integer wait_cycles = 0;
    integer total_cycles = 0;

    localparam IDLE = 2'b00;
    localparam LOAD_VECTOR = 2'b01;
    localparam WAIT_MATCH = 2'b10;
    localparam VECTOR_DONE = 2'b11;

    reg [1:0] state = IDLE;
    reg [1:0] next_state;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst_n, enable, in_0_0, in_0_1, in_0_2, in_0_3, in_1_0, in_1_1, in_1_2, in_1_3, out_opt, out_unopt, state, test_vector, wait_cycles);
    end

    wire tb_match;
    assign tb_match = (out_opt === out_unopt);

    stimulus_gen stim (
        .clk(clk),
        .rst_n(rst_n),
        .load_new(load_new),
        .enable(enable),
        .in_0_0(in_0_0), .in_0_1(in_0_1), .in_0_2(in_0_2), .in_0_3(in_0_3),
        .in_1_0(in_1_0), .in_1_1(in_1_1), .in_1_2(in_1_2), .in_1_3(in_1_3)
    );

    opt_model opt (
        .clk(clk),
        .rst_n(rst_n),
        .enable(enable),
        .in_0_0(in_0_0), .in_0_1(in_0_1), .in_0_2(in_0_2), .in_0_3(in_0_3),
        .in_1_0(in_1_0), .in_1_1(in_1_1), .in_1_2(in_1_2), .in_1_3(in_1_3),
        .out(out_opt)
    );

    unopt_model unopt (
        .clk(clk),
        .rst_n(rst_n),
        .enable(enable),
        .in_0_0(in_0_0), .in_0_1(in_0_1), .in_0_2(in_0_2), .in_0_3(in_0_3),
        .in_1_0(in_1_0), .in_1_1(in_1_1), .in_1_2(in_1_2), .in_1_3(in_1_3),
        .out(out_unopt)
    );

    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (rst_n && test_vector < TOTAL_VECTORS) begin
                    next_state = LOAD_VECTOR;
                end
            end
            
            LOAD_VECTOR: begin
                next_state = WAIT_MATCH;
            end
            
            WAIT_MATCH: begin
                if (tb_match) begin
                    next_state = VECTOR_DONE;
                end else if (wait_cycles >= MAX_WAIT_CYCLES) begin
                    next_state = VECTOR_DONE;  
                end
            end
            
            VECTOR_DONE: begin
                if (test_vector < TOTAL_VECTORS) begin
                    next_state = LOAD_VECTOR;
                end else begin
                    next_state = IDLE; 
                end
            end
        endcase
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            test_vector <= 0;
            wait_cycles <= 0;
            errors <= 0;
            load_new <= 0;
            total_cycles <= 0;
        end else begin
            state <= next_state;
            total_cycles <= total_cycles + 1;
            
            case (state)
                IDLE: begin
                    wait_cycles <= 0;
                    load_new <= 0;
                end
                
                LOAD_VECTOR: begin
                    load_new <= 1;
                    wait_cycles <= 0;
                    test_vector <= test_vector + 1;
                    $display("Time=%0t | Loading test vector %0d | enable=%b | in_0=[%d,%d,%d,%d] | in_1=[%d,%d,%d,%d]", 
                        $time, test_vector + 1, enable, in_0_0, in_0_1, in_0_2, in_0_3, in_1_0, in_1_1, in_1_2, in_1_3);
                end
                
                WAIT_MATCH: begin
                    load_new <= 0;
                    wait_cycles <= wait_cycles + 1;
                    
                    if (tb_match) begin
                        $display("Time=%0t | Vector %0d | enable=%b | in_0=[%d,%d,%d,%d] | in_1=[%d,%d,%d,%d] | out_opt=%d | out_unopt=%d | MATCH after %0d cycles", 
                            $time, test_vector, enable, in_0_0, in_0_1, in_0_2, in_0_3, in_1_0, in_1_1, in_1_2, in_1_3, out_opt, out_unopt, wait_cycles);
                    end else if (wait_cycles >= MAX_WAIT_CYCLES) begin
                        $display("Time=%0t | Vector %0d | enable=%b | in_0=[%d,%d,%d,%d] | in_1=[%d,%d,%d,%d] | out_opt=%d | out_unopt=%d | TIMEOUT after %0d cycles", 
                            $time, test_vector, enable, in_0_0, in_0_1, in_0_2, in_0_3, in_1_0, in_1_1, in_1_2, in_1_3, out_opt, out_unopt, wait_cycles);
                        errors <= errors + 1;
                    end
                end
                
                VECTOR_DONE: begin
                    if (test_vector >= TOTAL_VECTORS) begin
                        $display("=====================================");
                        $display("Simulation completed.");
                        $display("Total test vectors: %0d", TOTAL_VECTORS);
                        $display("Failed vectors (timeouts): %0d", errors);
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