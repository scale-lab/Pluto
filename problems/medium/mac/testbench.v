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


module stimulus_control_fsm #(
    parameter integer MAX_WAIT_CYCLES = 100,
    parameter integer TOTAL_VECTORS   = 200,
    parameter integer W               = 16
)(
    input  wire                   clk,
    input  wire                   rst,
    input  wire                   tb_match,
    input  wire                   done_opt,
    input  wire                   done_unopt,

    output reg                    load_new,
    output reg [1:0]              state,

    output reg [31:0]             test_vector,
    output reg [31:0]             wait_cycles,
    output reg [31:0]             errors,
    output reg [31:0]             total_cycles,

    output reg                    done
);

    localparam IDLE        = 2'b00;
    localparam LOAD_VECTOR = 2'b01;
    localparam WAIT_MATCH  = 2'b10;
    localparam VECTOR_DONE = 2'b11;

    reg [1:0] next_state;

    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (!rst && test_vector < TOTAL_VECTORS)
                    next_state = LOAD_VECTOR;
            end

            LOAD_VECTOR: begin
                next_state = WAIT_MATCH;
            end

            WAIT_MATCH: begin
                if (done_opt && done_unopt && tb_match)
                    next_state = VECTOR_DONE;
                else if (wait_cycles >= MAX_WAIT_CYCLES)
                    next_state = VECTOR_DONE;
            end

            VECTOR_DONE: begin
                if (test_vector < TOTAL_VECTORS)
                    next_state = LOAD_VECTOR;
                else
                    next_state = IDLE;
            end
        endcase
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state        <= IDLE;
            test_vector  <= 0;
            wait_cycles  <= 0;
            errors       <= 0;
            load_new     <= 0;
            total_cycles <= 0;
            done         <= 0;
        end else begin
            state        <= next_state;
            total_cycles <= total_cycles + 1;
            done         <= 0;

            case (state)
                IDLE: begin
                    load_new    <= 0;
                    wait_cycles <= 0;

                    if (test_vector >= TOTAL_VECTORS) begin
                        done <= 1;
                    end
                end

                LOAD_VECTOR: begin
                    load_new    <= 1;
                    wait_cycles <= 0;
                    test_vector <= test_vector + 1;
                end

                WAIT_MATCH: begin
                    load_new    <= 0;
                    wait_cycles <= wait_cycles + 1;

                    if (!tb_match && wait_cycles >= MAX_WAIT_CYCLES) begin
                        errors <= errors + 1;
                    end
                end

                VECTOR_DONE: begin
                    load_new <= 0;
                end
            endcase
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
    
    wire load_new;
    wire [1:0] state;
    integer test_vector;
    integer wait_cycles;
    integer errors;
    integer total_cycles;
    wire done;

    localparam IDLE        = 2'b00;
    localparam LOAD_VECTOR = 2'b01;
    localparam WAIT_MATCH  = 2'b10;
    localparam VECTOR_DONE = 2'b11;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst, start, A1, A2, A3, A4, B1, B2, B3, B4, 
                  Z_opt, Z_unopt, done_opt, done_unopt, state, test_vector, 
                  wait_cycles, errors, total_cycles, done, load_new);
    end

    wire tb_match;
    assign tb_match = (Z_opt === Z_unopt) && (done_opt === done_unopt);

    stimulus_gen #(.W(W)) stim (
        .clk(clk),
        .rst(rst),
        .load_new(load_new),
        .start(start),
        .A1(A1), .A2(A2), .A3(A3), .A4(A4),
        .B1(B1), .B2(B2), .B3(B3), .B4(B4)
    );

    opt_model #(.W(W)) opt (
        .clk(clk),
        .rst(rst),
        .start(start),
        .A1(A1), .A2(A2), .A3(A3), .A4(A4),
        .B1(B1), .B2(B2), .B3(B3), .B4(B4),
        .Z(Z_opt),
        .done(done_opt)
    );

    unopt_model #(.W(W)) unopt (
        .clk(clk),
        .rst(rst),
        .start(start),
        .A1(A1), .A2(A2), .A3(A3), .A4(A4),
        .B1(B1), .B2(B2), .B3(B3), .B4(B4),
        .Z(Z_unopt),
        .done(done_unopt)
    );

    stimulus_control_fsm #(
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES),
        .TOTAL_VECTORS(TOTAL_VECTORS),
        .W(W)
    ) fsm (
        .clk(clk),
        .rst(rst),
        .tb_match(tb_match),
        .done_opt(done_opt),
        .done_unopt(done_unopt),
        .load_new(load_new),
        .state(state),
        .test_vector(test_vector),
        .wait_cycles(wait_cycles),
        .errors(errors),
        .total_cycles(total_cycles),
        .done(done)
    );

    always @(posedge clk) begin
        if (!rst) begin
            if (state == LOAD_VECTOR) begin
                $display("Time=%0t | Loading test vector %0d | A=[%d,%d,%d,%d] | B=[%d,%d,%d,%d]", 
                    $time, test_vector, A1, A2, A3, A4, B1, B2, B3, B4);
            end

            if (state == WAIT_MATCH && wait_cycles == 0) begin
                $display("Time=%0t | Vector %0d applied | A=[%d,%d,%d,%d] | B=[%d,%d,%d,%d]",
                         $time, test_vector, A1, A2, A3, A4, B1, B2, B3, B4);
            end

            if (state == WAIT_MATCH && wait_cycles % 5 == 0) begin
                $display("Time=%0t | Vector %0d | Cycle %0d | A=[%d,%d,%d,%d] | B=[%d,%d,%d,%d] | Z_opt=%d | Z_unopt=%d | done_opt=%b | done_unopt=%b | match=%b",
                    $time, test_vector, wait_cycles, A1, A2, A3, A4, B1, B2, B3, B4, Z_opt, Z_unopt, done_opt, done_unopt, tb_match);
            end

            if (state == WAIT_MATCH && tb_match && done_opt && done_unopt) begin
                $display("Time=%0t | Vector %0d | A=[%d,%d,%d,%d] | B=[%d,%d,%d,%d] | Z_opt=%d | Z_unopt=%d | MATCH after %0d cycles", 
                    $time, test_vector, A1, A2, A3, A4, B1, B2, B3, B4, Z_opt, Z_unopt, wait_cycles);
            end

            if (state == WAIT_MATCH && !tb_match && wait_cycles >= MAX_WAIT_CYCLES) begin
                $display("Time=%0t | Vector %0d | A=[%d,%d,%d,%d] | B=[%d,%d,%d,%d] | Z_opt=%d | Z_unopt=%d | done_opt=%b | done_unopt=%b | TIMEOUT after %0d cycles", 
                    $time, test_vector, A1, A2, A3, A4, B1, B2, B3, B4, Z_opt, Z_unopt, done_opt, done_unopt, wait_cycles);
            end
        end
    end

    always @(posedge clk) begin
        if (!rst && done) begin
            $finish;
        end
    end

    initial begin
        #10000000  
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_VECTORS);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule