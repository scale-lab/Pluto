// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps / 1 ps

module stimulus_gen (
    input  wire        clk,
    input  wire        rst,       
    input  wire        load_new,
    output reg  [7:0]  x0,
    output reg  [7:0]  x1,
    output reg  [7:0]  x2,
    output reg  [7:0]  x3
);
    initial begin
        x0 = 0; x1 = 0; x2 = 0; x3 = 0;
    end

    always @(posedge clk) begin
        if (rst) begin
            x0 <= 8'd0; x1 <= 8'd0; x2 <= 8'd0; x3 <= 8'd0;
        end else if (load_new) begin
            x0 <= $random;
            x1 <= $random;
            x2 <= $random;
            x3 <= $random;
        end
    end
endmodule


module stimulus_control_fsm #(
    parameter integer MAX_WAIT_CYCLES = 50,
    parameter integer TOTAL_VECTORS   = 200
)(
    input  wire        clk,
    input  wire        rst,

    input  wire        tb_match,     
    output reg         load_new,
    output reg  [1:0]  state,

    output reg  [31:0] test_vector,
    output reg  [31:0] wait_cycles,
    output reg  [31:0] errors,
    output reg  [31:0] total_cycles,

    output reg         done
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
                if (tb_match || (wait_cycles >= MAX_WAIT_CYCLES))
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
                    if (test_vector >= TOTAL_VECTORS)
                        done <= 1;
                end

                LOAD_VECTOR: begin
                    load_new    <= 1;         
                    wait_cycles <= 0;
                    test_vector <= test_vector + 1;
                end

                WAIT_MATCH: begin
                    load_new    <= 0;
                    wait_cycles <= wait_cycles + 1;

                    if (!tb_match && (wait_cycles >= MAX_WAIT_CYCLES))
                        errors <= errors + 1;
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

    wire        load_new;
    wire [1:0]  state;
    wire [31:0] test_vector, wait_cycles, errors, total_cycles;
    wire        done;

    wire [7:0] x0, x1, x2, x3;
    wire [7:0] out_opt, out_unopt;

    reg [7:0] x0_d1, x1_d1, x2_d1, x3_d1;
    reg [7:0] x0_d2, x1_d2, x2_d2, x3_d2;
    reg [7:0] expected_max;

    wire [7:0] max01_d2 = (x0_d2 > x1_d2) ? x0_d2 : x1_d2;
    wire [7:0] max23_d2 = (x2_d2 > x3_d2) ? x2_d2 : x3_d2;
    wire [7:0] expected_comb = (max01_d2 > max23_d2) ? max01_d2 : max23_d2;

    always @(posedge clk) begin
        if (rst) begin
            x0_d1 <= 0; x1_d1 <= 0; x2_d1 <= 0; x3_d1 <= 0;
            x0_d2 <= 0; x1_d2 <= 0; x2_d2 <= 0; x3_d2 <= 0;
            expected_max <= 0;
        end else begin
            x0_d2 <= x0_d1; x1_d2 <= x1_d1; x2_d2 <= x2_d1; x3_d2 <= x3_d1;
            x0_d1 <= x0;    x1_d1 <= x1;    x2_d1 <= x2;    x3_d1 <= x3;

            expected_max <= expected_comb;
        end
    end

    wire tb_match;
    assign tb_match = (out_opt === out_unopt) && (out_opt === expected_max);

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1,
            clk, rst,
            load_new, state, test_vector, wait_cycles, errors, total_cycles, done,
            x0, x1, x2, x3,
            x0_d2, x1_d2, x2_d2, x3_d2,
            out_opt, out_unopt, expected_max, tb_match
        );
    end

    stimulus_gen stim (
        .clk(clk),
        .rst(rst),
        .load_new(load_new),
        .x0(x0), .x1(x1), .x2(x2), .x3(x3)
    );

    opt_model u_opt (
        .clk(clk),
        .rst(rst),
        .x0(x0), .x1(x1), .x2(x2), .x3(x3),
        .max_value(out_opt)
    );

    unopt_model u_unopt (
        .clk(clk),
        .rst(rst),
        .x0(x0), .x1(x1), .x2(x2), .x3(x3),
        .max_value(out_unopt)
    );

    stimulus_control_fsm #(
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES),
        .TOTAL_VECTORS(TOTAL_VECTORS)
    ) fsm (
        .clk(clk),
        .rst(rst),
        .tb_match(tb_match),
        .load_new(load_new),
        .state(state),
        .test_vector(test_vector),
        .wait_cycles(wait_cycles),
        .errors(errors),
        .total_cycles(total_cycles),
        .done(done)
    );

    localparam IDLE        = 2'b00;
    localparam LOAD_VECTOR = 2'b01;
    localparam WAIT_MATCH  = 2'b10;
    localparam VECTOR_DONE = 2'b11;

    always @(posedge clk) begin
        if (!rst) begin
            if (state == LOAD_VECTOR) begin
                $display("Time=%0t | Loading test vector %0d", $time, test_vector);
            end

            if (state == WAIT_MATCH && wait_cycles == 0) begin
                $display("Time=%0t | Vector %0d applied | x0=%0d x1=%0d x2=%0d x3=%0d",
                         $time, test_vector, x0, x1, x2, x3);
            end

            if (state == WAIT_MATCH && tb_match) begin
                $display("Time=%0t | Vector %0d | opt=%0d unopt=%0d expected=%0d | MATCH after %0d cycles",
                         $time, test_vector, out_opt, out_unopt, expected_max, wait_cycles);
            end

            if (state == WAIT_MATCH && !tb_match && (wait_cycles >= MAX_WAIT_CYCLES)) begin
                $display("Time=%0t | Vector %0d | opt=%0d unopt=%0d expected=%0d | TIMEOUT after %0d cycles",
                         $time, test_vector, out_opt, out_unopt, expected_max, wait_cycles);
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
