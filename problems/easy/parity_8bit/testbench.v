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
    input  wire [31:0] vec_index,
    output reg  [7:0]  din
);
    integer i;
    reg [7:0] test_patterns [0:49];

    initial begin
        din = 8'h00;

        test_patterns[0] = 8'h00;
        test_patterns[1] = 8'h01;
        test_patterns[2] = 8'h03;
        test_patterns[3] = 8'h55;
        test_patterns[4] = 8'hAA;
        test_patterns[5] = 8'hFF;
        test_patterns[6] = 8'h80;
        test_patterns[7] = 8'h7F;
        test_patterns[8] = 8'hF0;
        test_patterns[9] = 8'h0F;
        for (i = 0; i < 8; i = i + 1)
            test_patterns[10 + i] = (1 << i);
        test_patterns[18] = 8'h33;
        test_patterns[19] = 8'h35;
        test_patterns[20] = 8'hA5;
        test_patterns[21] = 8'h87;
        test_patterns[22] = 8'h96;
        for (i = 23; i < 50; i = i + 1)
            test_patterns[i] = $random;
    end

    always @(posedge clk) begin
        if (rst) begin
            din <= 8'h00;
        end else if (load_new) begin
            if (vec_index < 50)
                din <= test_patterns[vec_index];
            else
                din <= $random;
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
    input  wire [7:0]  in_s,
    input  wire        out_opt,
    input  wire        out_ref,

    output reg         load_new,
    output reg [1:0]   state,

    output reg [31:0]  test_vector,
    output reg [31:0]  wait_cycles,
    output reg [31:0]  errors,
    output reg [31:0]  total_cycles,

    output reg         done,
    output reg [31:0]  vec_index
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
            vec_index    <= 0;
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
                    load_new  <= 0;
                    vec_index <= vec_index + 1;
                end
            endcase
        end
    end

endmodule


module tb();
    wire [7:0] din;
    reg clk = 0;
    reg rst = 0;
    initial forever #5 clk = ~clk;

    wire dout_opt, dout_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("parity_8bit_wave.vcd");
        $dumpvars(1, din, dout_opt, dout_unopt);
    end

    wire tb_match;
    assign tb_match = (dout_opt === dout_unopt);

    wire load_new;
    wire [1:0] state;
    wire [31:0] test_vector;
    wire [31:0] wait_cycles_fsm;
    wire [31:0] errors_fsm;
    wire [31:0] total_cycles_fsm;
    wire done;
    wire [31:0] vec_index;

    parameter integer MAX_WAIT_CYCLES = 50;
    parameter integer TOTAL_VECTORS   = 200;

    stimulus_gen stimulus (
        .clk(clk),
        .rst(rst),
        .load_new(load_new),
        .vec_index(vec_index),
        .din(din)
    );

    opt_model parity_tree (
        .in(din),
        .clk(clk),
        .out(dout_opt)
    );

    unopt_model parity_area (
        .in(din),
        .clk(clk),
        .out(dout_unopt)
    );

    stimulus_control_fsm #(
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES),
        .TOTAL_VECTORS(TOTAL_VECTORS)
    ) fsm (
        .clk(clk),
        .rst(rst),
        .tb_match(tb_match),
        .in_s(din),
        .out_opt(dout_opt),
        .out_ref(dout_unopt),
        .load_new(load_new),
        .state(state),
        .test_vector(test_vector),
        .wait_cycles(wait_cycles_fsm),
        .errors(errors_fsm),
        .total_cycles(total_cycles_fsm),
        .done(done),
        .vec_index(vec_index)
    );

    initial begin
        rst = 1;
        #20 rst = 0;
    end

    always @(posedge clk) begin
        #1;
        clocks = clocks + 1;
        
        $display("Time=%0d | in=%h | opt_out=%b | unopt_out=%b | match=%b", 
            $time, din, dout_opt, dout_unopt, tb_match);
        
        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
            $display("MISMATCH: din = %h, opt = %b, unopt = %b", din, dout_opt, dout_unopt);
        end

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %1d out of %1d samples", errors, clocks);
            $display("First error at: %0d ps (if any)", errortime);
            $display("Simulation finished at %0d ps", $time);
            $finish;
        end
    end

    initial begin
        #200000000
        $display("TIMEOUT");
        $finish();
    end
endmodule
