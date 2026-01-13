// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        load_new,
    output reg         start,
    output reg  [15:0] data_in
);

    initial begin
        start   = 1'b0;
        data_in = 16'd0;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            start   <= 1'b0;
            data_in <= 16'd0;
        end else if (load_new) begin
            start   <= 1'b1;
            data_in <= $random;
        end else begin
            start <= 1'b0;  
        end
    end
endmodule


module stimulus_control_fsm #(
    parameter integer MAX_WAIT_CYCLES = 50,
    parameter integer TOTAL_VECTORS   = 200
)(
    input  wire        clk,
    input  wire        rst_n,

    input  wire        tb_match,
    input  wire        done_match,
    input  wire        done_opt,
    input  wire        done_unopt,

    input  wire        start,
    input  wire [15:0] data_in,
    input  wire [31:0] out_opt,
    input  wire [31:0] out_unopt,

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
                if (rst_n && (test_vector < TOTAL_VECTORS))
                    next_state = LOAD_VECTOR;
            end

            LOAD_VECTOR: begin
                next_state = WAIT_MATCH;
            end

            WAIT_MATCH: begin
                if (done_opt && done_unopt && tb_match && done_match)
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

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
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

                    if (done_opt && done_unopt) begin
                        if (!(tb_match && done_match))
                            errors <= errors + 1;
                    end else if (wait_cycles >= MAX_WAIT_CYCLES) begin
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

    reg rst_n = 0;
    initial begin
        #20 rst_n = 1;
    end

    parameter integer MAX_WAIT_CYCLES = 50;
    parameter integer TOTAL_VECTORS   = 200;

    wire        start;
    wire [15:0] data_in;
    wire [31:0] out_opt, out_unopt;
    wire        done_opt, done_unopt;

    wire load_new;

    wire tb_match   = (out_opt   === out_unopt);
    wire done_match = (done_opt  === done_unopt);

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
        $dumpvars(1, clk, rst_n, start, data_in, out_opt, out_unopt, done_opt, done_unopt,
                  load_new, state, test_vector, wait_cycles, errors, total_cycles, done);
    end

    stimulus_gen stim (
        .clk(clk),
        .rst_n(rst_n),
        .load_new(load_new),
        .start(start),
        .data_in(data_in)
    );

    opt_model opt_model (
        .clk(clk),
        .rst(~rst_n),
        .start(start),
        .data_in(data_in),
        .result(out_opt),
        .done(done_opt)
    );

    unopt_model unopt_model (
        .clk(clk),
        .rst(~rst_n),
        .start(start),
        .data_in(data_in),
        .result(out_unopt),
        .done(done_unopt)
    );

    stimulus_control_fsm #(
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES),
        .TOTAL_VECTORS(TOTAL_VECTORS)
    ) fsm (
        .clk(clk),
        .rst_n(rst_n),

        .tb_match(tb_match),
        .done_match(done_match),
        .done_opt(done_opt),
        .done_unopt(done_unopt),

        .start(start),
        .data_in(data_in),
        .out_opt(out_opt),
        .out_unopt(out_unopt),

        .load_new(load_new),
        .state(state),
        .test_vector(test_vector),
        .wait_cycles(wait_cycles),
        .errors(errors),
        .total_cycles(total_cycles),
        .done(done)
    );

    always @(posedge clk) begin
        if (rst_n) begin
            if (state == LOAD_VECTOR) begin
                $display("Time=%0t | Loading test vector %0d | start=%b | data_in=%0d (0x%0h)",
                         $time, test_vector, start, data_in, data_in);
            end

            if (state == WAIT_MATCH) begin
                if (done_opt && done_unopt) begin
                    if (tb_match && done_match) begin
                        $display("Time=%0t | Vector %0d | data_in=%0d | result_opt=%0d | result_unopt=%0d | done_opt=%b | done_unopt=%b | MATCH after %0d cycles",
                                 $time, test_vector, data_in, out_opt, out_unopt, done_opt, done_unopt, wait_cycles);
                    end else begin
                        $display("Time=%0t | Vector %0d | data_in=%0d | result_opt=%0d | result_unopt=%0d | done_opt=%b | done_unopt=%b | MISMATCH after %0d cycles",
                                 $time, test_vector, data_in, out_opt, out_unopt, done_opt, done_unopt, wait_cycles);
                    end
                end else if (wait_cycles >= MAX_WAIT_CYCLES) begin
                    $display("Time=%0t | Vector %0d | data_in=%0d | result_opt=%0d | result_unopt=%0d | done_opt=%b | done_unopt=%b | TIMEOUT after %0d cycles",
                             $time, test_vector, data_in, out_opt, out_unopt, done_opt, done_unopt, wait_cycles);
                end
            end
        end
    end

    always @(posedge clk) begin
        if (rst_n && done) begin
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
