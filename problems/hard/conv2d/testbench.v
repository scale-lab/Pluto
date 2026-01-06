// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input  wire        clk,
    input  wire        rst,
    input  wire        load_new,
    output reg [71:0]  image,
    output reg [31:0]  kernel
);
    integer i;
    initial begin
        image  = 0;
        kernel = 0;
    end

    always @(posedge clk) begin
        if (rst) begin
            image  <= 0;
            kernel <= 0;
        end else if (load_new) begin
            for (i = 0; i < 9; i = i + 1)
                image[i*8 +: 8] <= $random;
            for (i = 0; i < 4; i = i + 1)
                kernel[i*8 +: 8] <= $random;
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
        #20 rst = 0;
    end

    parameter integer MAX_WAIT_CYCLES = 50;
    parameter integer TOTAL_VECTORS   = 200;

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

    wire load_new;

    wire [71:0] image;
    wire [31:0] kernel;

    wire        in_valid;
    assign in_valid = (state == WAIT_MATCH);

    wire        out_valid_opt;
    wire        out_valid_ref;
    wire [63:0] result_opt;
    wire [63:0] result_ref;

    wire tb_match;
    assign tb_match = (out_valid_opt && out_valid_ref && (result_opt === result_ref));

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst, load_new, in_valid, image, kernel, result_opt, result_ref,
                  out_valid_opt, out_valid_ref,
                  state, test_vector, wait_cycles, errors, total_cycles, done);
    end

    stimulus_gen stim (
        .clk(clk),
        .rst(rst),
        .load_new(load_new),
        .image(image),
        .kernel(kernel)
    );

    opt_model u_opt (
        .clk(clk),
        .rstn(!rst),
        .in_valid(in_valid),
        .image(image),
        .kernel(kernel),
        .out_valid(out_valid_opt),
        .result(result_opt)
    );

    unopt_model u_ref (
        .clk(clk),
        .rstn(!rst),
        .in_valid(in_valid),
        .image(image),
        .kernel(kernel),
        .out_valid(out_valid_ref),
        .result(result_ref)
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

    always @(posedge clk) begin
        if (!rst) begin
            if (state == LOAD_VECTOR) begin
                $display("Time=%0t | Loading test vector %0d", $time, test_vector);
                $display(" image   = %h", image);
                $display(" kernel  = %h", kernel);
            end

            if (state == WAIT_MATCH) begin
                if (wait_cycles % 5 == 0 || out_valid_opt || out_valid_ref) begin
                    $display("Time=%0t | Vector %0d | Cycle %0d", $time, test_vector, wait_cycles);
                    $display(" opt     = %h (valid=%b)", result_opt, out_valid_opt);
                    $display(" unopt   = %h (valid=%b)", result_ref, out_valid_ref);
                    $display(" match   = %b", tb_match);
                    $display("------------------------------");
                end

                if (tb_match) begin
                    $display("Time=%0t | Vector %0d | MATCH after %0d cycles", $time, test_vector, wait_cycles);
                    $display(" image   = %h", image);
                    $display(" kernel  = %h", kernel);
                    $display(" result  = %h", result_opt);
                end

                if (!tb_match && wait_cycles >= MAX_WAIT_CYCLES) begin
                    $display("Time=%0t | Vector %0d | TIMEOUT after %0d cycles", $time, test_vector, wait_cycles);
                    $display(" opt     = %h (valid=%b)", result_opt, out_valid_opt);
                    $display(" unopt   = %h (valid=%b)", result_ref, out_valid_ref);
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
