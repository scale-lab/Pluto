// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps / 1 ps

module stimulus_gen (
    input  clk,
    input  rst,
    input  load_new,
    output reg [7:0] in
);
    initial in = 0;

    always @(posedge clk) begin
        if (rst)
            in <= 0;
        else if (load_new)
            in <= $random;
    end
endmodule


module stimulus_control_fsm #(
    parameter integer MAX_WAIT_CYCLES = 100,
    parameter integer TOTAL_VECTORS   = 200
)(
    input  wire              clk,
    input  wire              rst,
    input  wire              tb_match,
    input  wire [7:0]        in_s,
    input  wire signed [31:0] out_opt,
    input  wire signed [31:0] out_ref,

    output reg               load_new,
    output reg [1:0]         state,

    output reg [31:0]        test_vector,
    output reg [31:0]        wait_cycles,
    output reg [31:0]        errors,
    output reg [31:0]        total_cycles,

    output reg               done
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


module tb_polynomial_4();

    reg clk = 0;
    reg rst = 0;
    initial forever #5 clk = ~clk;

    wire [7:0] in;
    wire signed [31:0] out_opt, out_unopt;

    parameter integer MAX_WAIT_CYCLES = 50;
    parameter integer TOTAL_VECTORS   = 200;

    wire load_new;

    wire [1:0] state;
    wire [31:0] test_vector;
    wire [31:0] wait_cycles;
    wire [31:0] errors;
    wire [31:0] total_cycles;
    wire done;

    wire tb_match;
    assign tb_match = (out_opt === out_unopt);

    localparam IDLE        = 2'b00;
    localparam LOAD_VECTOR = 2'b01;
    localparam WAIT_MATCH  = 2'b10;
    localparam VECTOR_DONE = 2'b11;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst, load_new, in, out_opt, out_unopt,
                  state, test_vector, wait_cycles, errors, total_cycles, done);
    end

    stimulus_gen stim (
        .clk(clk),
        .rst(rst),
        .load_new(load_new),
        .in(in)
    );

    opt_model opt_model (
        .clk(clk),
        .rst(rst),
        .in_0(in),
        .out(out_opt)
    );

    unopt_model unopt_model (
        .clk(clk),
        .rst(rst),
        .in_0(in),
        .out(out_unopt)
    );

    stimulus_control_fsm #(
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES),
        .TOTAL_VECTORS(TOTAL_VECTORS)
    ) fsm (
        .clk(clk),
        .rst(rst),
        .tb_match(tb_match),
        .in_s(in),
        .out_opt(out_opt),
        .out_ref(out_unopt),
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
                $display("Time=%0t | Vector %0d applied | x=%0d (0x%0h)",
                         $time, test_vector, $signed(in), in);

            if (state == WAIT_MATCH && tb_match)
                $display("Time=%0t | Vector %0d | x=%0d | opt_y=%0d | unopt_y=%0d | MATCH after %0d cycles",
                         $time, test_vector, $signed(in), out_opt, out_unopt, wait_cycles);

            if (state == WAIT_MATCH && !tb_match && wait_cycles >= MAX_WAIT_CYCLES)
                $display("Time=%0t | Vector %0d | x=%0d | opt_y=%0d | unopt_y=%0d | TIMEOUT after %0d cycles",
                         $time, test_vector, $signed(in), out_opt, out_unopt, wait_cycles);
        end
    end

    always @(posedge clk) begin
        if (!rst && done) begin
            $finish;
        end
    end

    initial begin
        #1000000
        $display("TIMEOUT");
        $finish;
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_VECTORS);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
