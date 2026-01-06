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
    output reg         sel,
    output reg [7:0]   a1,
    output reg [7:0]   b1,
    output reg [7:0]   a2,
    output reg [7:0]   b2
);
    initial begin
        sel = 0;
        a1  = 0;
        b1  = 0;
        a2  = 0;
        b2  = 0;
    end

    always @(posedge clk) begin
        if (rst) begin
            sel <= 0;
            a1  <= 0;
            b1  <= 0;
            a2  <= 0;
            b2  <= 0;
        end else if (load_new) begin
            sel <= $random;   
            a1  <= $random;
            b1  <= $random;
            a2  <= $random;
            b2  <= $random;
        end
    end
endmodule



module stimulus_control_fsm #(
    parameter integer MAX_WAIT_CYCLES = 100,
    parameter integer TOTAL_VECTORS   = 200
)(
    input  wire        clk,
    input  wire        rst,
    input  wire        tb_match,

    input  wire        sel_s,
    input  wire [7:0]  a1_s,
    input  wire [7:0]  b1_s,
    input  wire [7:0]  a2_s,
    input  wire [7:0]  b2_s,
    input  wire [15:0] out_opt,
    input  wire [15:0] out_ref,

    output reg         load_new,
    output reg [1:0]   state,

    output reg [31:0]  test_vector,
    output reg [31:0]  wait_cycles,
    output reg [31:0]  errors,
    output reg [31:0]  total_cycles,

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
            IDLE:
                if (!rst && test_vector < TOTAL_VECTORS)
                    next_state = LOAD_VECTOR;

            LOAD_VECTOR:
                next_state = WAIT_MATCH;

            WAIT_MATCH:
                if (tb_match || wait_cycles >= MAX_WAIT_CYCLES)
                    next_state = VECTOR_DONE;

            VECTOR_DONE:
                if (test_vector < TOTAL_VECTORS)
                    next_state = LOAD_VECTOR;
                else
                    next_state = IDLE;

            default:
                next_state = IDLE;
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
                    load_new    <= 1;              // one-cycle pulse
                    wait_cycles <= 0;
                    test_vector <= test_vector + 1; // counts 1..TOTAL_VECTORS
                end

                WAIT_MATCH: begin
                    load_new    <= 0;
                    wait_cycles <= wait_cycles + 1;

                    if (!tb_match && wait_cycles >= MAX_WAIT_CYCLES)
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
    reg rst = 0;
    initial forever #5 clk = ~clk;

    wire        sel;
    wire [7:0]  a1, b1, a2, b2;
    wire [15:0] result_opt, result_unopt;

    parameter integer MAX_WAIT_CYCLES = 50;
    parameter integer TOTAL_VECTORS   = 200;

    wire        load_new;
    wire [1:0]  state;
    wire [31:0] test_vector;
    wire [31:0] wait_cycles;
    wire [31:0] errors;
    wire [31:0] total_cycles;
    wire        done;

    wire tb_match;
    assign tb_match = (result_opt === result_unopt);

    localparam IDLE        = 2'b00;
    localparam LOAD_VECTOR = 2'b01;
    localparam WAIT_MATCH  = 2'b10;
    localparam VECTOR_DONE = 2'b11;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst, load_new,
                  sel, a1, b1, a2, b2,
                  result_opt, result_unopt,
                  state, test_vector, wait_cycles, errors, total_cycles, done);
    end

    stimulus_gen stim1 (
        .clk(clk),
        .rst(rst),
        .load_new(load_new),
        .sel(sel),
        .a1(a1),
        .b1(b1),
        .a2(a2),
        .b2(b2)
    );

    opt_model opt_model (
        .clk(clk),
        .sel(sel),
        .a1(a1),
        .b1(b1),
        .a2(a2),
        .b2(b2),
        .result(result_opt)
    );

    unopt_model unopt_model (
        .clk(clk),
        .sel(sel),
        .a1(a1),
        .b1(b1),
        .a2(a2),
        .b2(b2),
        .result(result_unopt)
    );

    stimulus_control_fsm #(
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES),
        .TOTAL_VECTORS(TOTAL_VECTORS)
    ) fsm (
        .clk(clk),
        .rst(rst),
        .tb_match(tb_match),

        .sel_s(sel),
        .a1_s(a1),
        .b1_s(b1),
        .a2_s(a2),
        .b2_s(b2),
        .out_opt(result_opt),
        .out_ref(result_unopt),

        .load_new(load_new),
        .state(state),

        .test_vector(test_vector),
        .wait_cycles(wait_cycles),
        .errors(errors),
        .total_cycles(total_cycles),

        .done(done)
    );

    initial begin
        rst = 1;
        #20 rst = 0;
    end

    always @(posedge clk) begin
        if (!rst) begin
            if (state == LOAD_VECTOR)
                $display("Time=%0t | Loading test vector %0d", $time, test_vector);

            if (state == WAIT_MATCH && wait_cycles == 0)
                $display("Time=%0t | Vector %0d applied | sel=%b | a1=%h b1=%h | a2=%h b2=%h",
                         $time, test_vector, sel, a1, b1, a2, b2);

            if (state == WAIT_MATCH && tb_match)
                $display("Time=%0t | Vector %0d | sel=%b | a1=%h b1=%h | a2=%h b2=%h | opt=%h | unopt=%h | MATCH after %0d cycles",
                         $time, test_vector, sel, a1, b1, a2, b2, result_opt, result_unopt, wait_cycles);

            if (state == WAIT_MATCH && !tb_match && wait_cycles >= MAX_WAIT_CYCLES)
                $display("Time=%0t | Vector %0d | sel=%b | a1=%h b1=%h | a2=%h b2=%h | opt=%h | unopt=%h | TIMEOUT after %0d cycles",
                         $time, test_vector, sel, a1, b1, a2, b2, result_opt, result_unopt, wait_cycles);
        end
    end

    always @(posedge clk) begin
        if (!rst && done) begin
            $display("Simulation completed.");
            $display("Total simulation cycles: %0d", total_cycles);
            $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_VECTORS);
            $finish;
        end
    end

    initial begin
        #1000000
        $display("TIMEOUT");
        $finish;
    end

endmodule
