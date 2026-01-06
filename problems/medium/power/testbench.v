// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps


module stimulus_gen (
    input  wire              clk,
    input  wire              rst,
    input  wire              load_new,
    output reg  signed [7:0] in_0,
    output reg  signed [3:0] in_1
);

    reg signed [3:0] exp_counter;

    initial begin
        in_0 = 0;
        in_1 = 0;
        exp_counter = -8;  
    end

    always @(posedge clk) begin
        if (rst) begin
            in_0       <= 0;
            in_1       <= 0;
            exp_counter <= -8;
        end else if (load_new) begin
            in_0 <= $signed($random);  

            in_1 <= exp_counter;

            if (exp_counter == 7)
                exp_counter <= -8;
            else
                exp_counter <= exp_counter + 1;
        end
    end
endmodule



module stimulus_control_fsm #(
    parameter integer MAX_WAIT_CYCLES = 100,
    parameter integer TOTAL_VECTORS   = 200
)(
    input  wire               clk,
    input  wire               rst,
    input  wire               tb_match,

    input  wire signed [7:0]  in_0,
    input  wire signed [3:0]  in_1,
    input  wire signed [15:0] out_opt,
    input  wire signed [15:0] out_ref,

    output reg                load_new,
    output reg [1:0]          state,

    output reg [31:0]         test_vector,
    output reg [31:0]         wait_cycles,
    output reg [31:0]         errors,
    output reg [31:0]         total_cycles,

    output reg                done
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
                if (tb_match || wait_cycles >= MAX_WAIT_CYCLES)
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

    always @(posedge clk) begin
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

    reg clk = 0;
    initial forever #5 clk = ~clk;

    reg rst = 1;
    initial begin
        #20 rst = 0;
    end

    parameter integer MAX_WAIT_CYCLES = 50;
    parameter integer TOTAL_VECTORS   = 200;

    wire signed [7:0]  in_0;
    wire signed [3:0]  in_1;
    wire signed [15:0] out_opt;
    wire signed [15:0] out_unopt;
    wire               valid_out_opt;
    wire               valid_out_unopt;

    wire load_new;

    wire tb_match;
    assign tb_match = (out_opt === out_unopt) && valid_out_opt && valid_out_unopt;

    wire [1:0]  state;
    wire [31:0] test_vector;
    wire [31:0] wait_cycles;
    wire [31:0] errors;
    wire [31:0] total_cycles;
    wire        done;

    localparam IDLE        = 2'b00;
    localparam LOAD_VECTOR = 2'b01;
    localparam WAIT_MATCH  = 2'b10;
    localparam VECTOR_DONE = 2'b11;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst, load_new,
                     in_0, in_1,
                     out_opt, out_unopt,
                     valid_out_opt, valid_out_unopt,
                     state, test_vector, wait_cycles, errors, total_cycles, done);
    end

    stimulus_gen stim (
        .clk     (clk),
        .rst     (rst),
        .load_new(load_new),
        .in_0    (in_0),
        .in_1    (in_1)
    );

    opt_model u_opt (
        .clk      (clk),
        .reset    (rst),      
        .in_0     (in_0),
        .in_1     (in_1),
        .out      (out_opt),
        .valid_out(valid_out_opt)
    );

    unopt_model u_unopt (
        .clk      (clk),
        .reset    (rst),       
        .in_0     (in_0),
        .in_1     (in_1),
        .out      (out_unopt),
        .valid_out(valid_out_unopt)
    );

    stimulus_control_fsm #(
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES),
        .TOTAL_VECTORS  (TOTAL_VECTORS)
    ) fsm (
        .clk        (clk),
        .rst        (rst),
        .tb_match   (tb_match),
        .in_0       (in_0),
        .in_1       (in_1),
        .out_opt    (out_opt),
        .out_ref    (out_unopt),
        .load_new   (load_new),
        .state      (state),
        .test_vector(test_vector),
        .wait_cycles(wait_cycles),
        .errors     (errors),
        .total_cycles(total_cycles),
        .done       (done)
    );

    always @(posedge clk) begin
        if (!rst) begin
            if (state == LOAD_VECTOR) begin
                $display("Time=%0t | Loading test vector %0d | base=%0d | exp=%0d",
                         $time, test_vector, in_0, in_1);
            end

            if (state == WAIT_MATCH && wait_cycles == 0) begin
                $display("Time=%0t | Vector %0d applied | base=%0d | exp=%0d",
                         $time, test_vector, in_0, in_1);
            end

            if (state == WAIT_MATCH && tb_match) begin
                $display("Time=%0t | Vector %0d | base=%0d | exp=%0d | opt_out=%0d | unopt_out=%0d | opt_valid=%b | unopt_valid=%b | MATCH after %0d cycles",
                         $time, test_vector, in_0, in_1, out_opt, out_unopt, valid_out_opt, valid_out_unopt, wait_cycles);
            end

            if (state == WAIT_MATCH && !tb_match && wait_cycles >= MAX_WAIT_CYCLES) begin
                if (!valid_out_opt || !valid_out_unopt) begin
                    $display("Time=%0t | Vector %0d | base=%0d | exp=%0d | opt_valid=%b | unopt_valid=%b | TIMEOUT - outputs not valid after %0d cycles",
                             $time, test_vector, in_0, in_1, valid_out_opt, valid_out_unopt, wait_cycles);
                end else begin
                    $display("Time=%0t | Vector %0d | base=%0d | exp=%0d | opt_out=%0d | unopt_out=%0d  | opt_valid=%b | unopt_valid=%b | MISMATCH after %0d cycles",
                             $time, test_vector, in_0, in_1, out_opt, out_unopt, valid_out_opt, valid_out_unopt, wait_cycles);
                end
            end
        end
    end

    always @(posedge clk) begin
        if (!rst && done) begin
            $display("Simulation completed.");
            $display("Total simulation cycles: %0d", total_cycles);
            $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_VECTORS);
            $display("Simulation finished at %0t ps", $time);
            $finish;
        end
    end

    initial begin
        #10000000
        $display("TIMEOUT");
        $finish();
    end

endmodule
