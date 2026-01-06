// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen #(parameter WIDTH=8) (
    input  wire              clk,
    input  wire              rst,
    input  wire              load_new,
    output reg  [WIDTH-1:0]   x
);
    initial x = {WIDTH{1'b0}};

    always @(posedge clk) begin
        if (rst) begin
            x <= {WIDTH{1'b0}};
        end else if (load_new) begin
            x <= $random;
        end
    end
endmodule



module stimulus_control_fsm #(
    parameter integer MAX_WAIT_CYCLES = 50,
    parameter integer TOTAL_VECTORS   = 200
)(
    input  wire              clk,
    input  wire              rst,
    input  wire              tb_match,

    input  wire [31:0]       x_log,
    input  wire [31:0]       out_opt_log,
    input  wire [31:0]       out_ref_log,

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



module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk;

    reg rst = 1;
    initial begin
        #12 rst = 0;
    end

    parameter integer WIDTH          = 8;
    parameter integer OUT_WIDTH      = 16;
    parameter integer MAX_WAIT_CYCLES = 50;
    parameter integer TOTAL_VECTORS   = 200;

    wire [WIDTH-1:0]     x;
    wire [OUT_WIDTH-1:0] out_opt, out_ref;

    wire load_new;

    wire tb_match;
    assign tb_match = (out_opt === out_ref);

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
        $dumpvars(1, clk, rst, load_new, x, out_opt, out_ref,
                  state, test_vector, wait_cycles, errors, total_cycles, done);
    end

    stimulus_gen #(.WIDTH(WIDTH)) stim (
        .clk(clk),
        .rst(rst),
        .load_new(load_new),
        .x(x)
    );

    opt_model u_opt (
        .clk(clk),
        .rst(rst),
        .x(x),
        .out(out_opt)
    );

    unopt_model u_ref (
        .clk(clk),
        .rst(rst),
        .x(x),
        .out(out_ref)
    );

    stimulus_control_fsm #(
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES),
        .TOTAL_VECTORS(TOTAL_VECTORS)
    ) fsm (
        .clk(clk),
        .rst(rst),
        .tb_match(tb_match),

        .x_log({{(32-WIDTH){1'b0}}, x}),
        .out_opt_log({{(32-OUT_WIDTH){1'b0}}, out_opt}),
        .out_ref_log({{(32-OUT_WIDTH){1'b0}}, out_ref}),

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
                $display("Time=%0t | Loading test vector %0d", $time, test_vector);
            end

            if (state == WAIT_MATCH && wait_cycles == 0) begin
                $display("Time=%0t | Vector %0d applied | x=%0h",
                         $time, test_vector, x);
            end

            if (state == WAIT_MATCH && tb_match) begin
                $display("Time=%0t | Vector %0d | x=%0h | opt_out=%0h | ref_out=%0h | MATCH after %0d cycles",
                         $time, test_vector, x, out_opt, out_ref, wait_cycles);
            end

            if (state == WAIT_MATCH && !tb_match && wait_cycles >= MAX_WAIT_CYCLES) begin
                $display("Time=%0t | Vector %0d | x=%0h | opt_out=%0h | ref_out=%0h | TIMEOUT after %0d cycles",
                         $time, test_vector, x, out_opt, out_ref, wait_cycles);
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
