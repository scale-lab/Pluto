// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen #(parameter W = 16) (
    input clk,
    input rst,
    input load_new,  
    output reg start,
    output reg [W-1:0] A1, A2, A3, A4,
    output reg [W-1:0] B1, B2, B3, B4
);

    initial begin
        start = 0;
        A1 = 0; A2 = 0; A3 = 0; A4 = 0;
        B1 = 0; B2 = 0; B3 = 0; B4 = 0;
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            start <= 0;
            A1 <= 0; A2 <= 0; A3 <= 0; A4 <= 0;
            B1 <= 0; B2 <= 0; B3 <= 0; B4 <= 0;
        end else if (load_new) begin
            start <= 1; 
            A1 <= $random; A2 <= $random; A3 <= $random; A4 <= $random;
            B1 <= $random; B2 <= $random; B3 <= $random; B4 <= $random;
        end else begin
            start <= 0; 
        end
    end
    
endmodule

module tb();

    parameter W = 16;
    
    reg clk = 0;
    initial forever #5 clk = ~clk; 

    reg rst = 1;
    initial begin
        #20 rst = 0; 
    end

    parameter MAX_WAIT_CYCLES = 50;    
    parameter TOTAL_VECTORS = 200;    

    wire start;
    wire [W-1:0] A1, A2, A3, A4;
    wire [W-1:0] B1, B2, B3, B4;
    wire [2*W+1:0] Z_opt, Z_unopt;
    wire done_opt, done_unopt;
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
        $dumpvars(1, clk, rst, start, A1, A2, A3, A4, B1, B2, B3, B4, Z_opt, Z_unopt, done_opt, done_unopt, state, test_vector, wait_cycles);
    end

    wire tb_match;
    assign tb_match = (Z_opt === Z_unopt) && (done_opt === done_unopt);

    stimulus_gen #(W) stim (
        .clk(clk),
        .rst(rst),
        .load_new(load_new),
        .start(start),
        .A1(A1), .A2(A2), .A3(A3), .A4(A4),
        .B1(B1), .B2(B2), .B3(B3), .B4(B4)
    );

    opt_model #(W) opt (
        .clk(clk),
        .rst(rst),
        .start(start),
        .A1(A1), .A2(A2), .A3(A3), .A4(A4),
        .B1(B1), .B2(B2), .B3(B3), .B4(B4),
        .Z(Z_opt),
        .done(done_opt)
    );

    unopt_model #(W) unopt (
        .clk(clk),
        .rst(rst),
        .start(start),
        .A1(A1), .A2(A2), .A3(A3), .A4(A4),
        .B1(B1), .B2(B2), .B3(B3), .B4(B4),
        .Z(Z_unopt),
        .done(done_unopt)
    );

    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (!rst && test_vector < TOTAL_VECTORS) begin
                    next_state = LOAD_VECTOR;
                end
            end
            
            LOAD_VECTOR: begin
                next_state = WAIT_MATCH;
            end
            
            WAIT_MATCH: begin
                if (done_opt && done_unopt && tb_match) begin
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

    always @(posedge clk or posedge rst) begin
        if (rst) begin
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
                    $display("Time=%0t | Loading test vector %0d | A=[%d,%d,%d,%d] | B=[%d,%d,%d,%d]", 
                        $time, test_vector + 1, A1, A2, A3, A4, B1, B2, B3, B4);
                end
                
                WAIT_MATCH: begin
                    load_new <= 0;
                    wait_cycles <= wait_cycles + 1;
                    
                    if (wait_cycles % 5 == 0 || done_opt || done_unopt) begin
                        $display("Time=%0t | Vector %0d | Cycle %0d | A=[%d,%d,%d,%d] | B=[%d,%d,%d,%d] | Z_opt=%d | Z_unopt=%d | done_opt=%b | done_unopt=%b | match=%b",
                            $time, test_vector, wait_cycles, A1, A2, A3, A4, B1, B2, B3, B4, Z_opt, Z_unopt, done_opt, done_unopt, tb_match);
                    end
                    
                    if (tb_match) begin
                        $display("Time=%0t | Vector %0d | A=[%d,%d,%d,%d] | B=[%d,%d,%d,%d] | Z_opt=%d | Z_unopt=%d | MATCH after %0d cycles", 
                            $time, test_vector, A1, A2, A3, A4, B1, B2, B3, B4, Z_opt, Z_unopt, wait_cycles);
                    end else if (wait_cycles >= MAX_WAIT_CYCLES) begin
                        $display("Time=%0t | Vector %0d | A=[%d,%d,%d,%d] | B=[%d,%d,%d,%d] | Z_opt=%d | Z_unopt=%d | done_opt=%b | done_unopt=%b | TIMEOUT after %0d cycles", 
                            $time, test_vector, A1, A2, A3, A4, B1, B2, B3, B4, Z_opt, Z_unopt, done_opt, done_unopt, wait_cycles);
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