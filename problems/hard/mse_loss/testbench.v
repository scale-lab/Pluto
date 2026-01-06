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
    output reg               enable,
    output reg signed [3:0]   in_0_0, in_0_1, in_0_2, in_0_3,
    output reg signed [3:0]   in_1_0, in_1_1, in_1_2, in_1_3
);
    initial begin
        enable = 0;
        in_0_0 = 0; in_0_1 = 0; in_0_2 = 0; in_0_3 = 0;
        in_1_0 = 0; in_1_1 = 0; in_1_2 = 0; in_1_3 = 0;
    end

    always @(posedge clk) begin
        if (rst) begin
            enable <= 0;
            in_0_0 <= 0; in_0_1 <= 0; in_0_2 <= 0; in_0_3 <= 0;
            in_1_0 <= 0; in_1_1 <= 0; in_1_2 <= 0; in_1_3 <= 0;
        end else if (load_new) begin
            enable <= ($random % 2);
            in_0_0 <= $random; in_0_1 <= $random; in_0_2 <= $random; in_0_3 <= $random;
            in_1_0 <= $random; in_1_1 <= $random; in_1_2 <= $random; in_1_3 <= $random;
        end
    end
endmodule


// ---------------------------
// Control FSM (same style as your reference TB)
// ---------------------------
module stimulus_control_fsm #(
    parameter integer MAX_WAIT_CYCLES = 50,
    parameter integer TOTAL_VECTORS   = 200
)(
    input  wire              clk,
    input  wire              rst,
    input  wire              tb_match,

    // (passed in for logging / waveform parity)
    input  wire              enable,
    input  wire signed [3:0] in_0_0, in_0_1, in_0_2, in_0_3,
    input  wire signed [3:0] in_1_0, in_1_1, in_1_2, in_1_3,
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


// ---------------------------
// Top-level TB
// ---------------------------
module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk;

    reg rst = 1;
    initial begin
        #20 rst = 0;
    end

    parameter integer MAX_WAIT_CYCLES = 50;
    parameter integer TOTAL_VECTORS   = 200;

    wire enable;
    wire signed [3:0] in_0_0, in_0_1, in_0_2, in_0_3;
    wire signed [3:0] in_1_0, in_1_1, in_1_2, in_1_3;

    wire signed [31:0] out_opt;
    wire signed [31:0] out_ref;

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
        $dumpvars(1, clk, rst, load_new,
                  enable,
                  in_0_0, in_0_1, in_0_2, in_0_3,
                  in_1_0, in_1_1, in_1_2, in_1_3,
                  out_opt, out_ref,
                  state, test_vector, wait_cycles, errors, total_cycles, done);
    end

    stimulus_gen stim (
        .clk(clk),
        .rst(rst),
        .load_new(load_new),
        .enable(enable),
        .in_0_0(in_0_0), .in_0_1(in_0_1), .in_0_2(in_0_2), .in_0_3(in_0_3),
        .in_1_0(in_1_0), .in_1_1(in_1_1), .in_1_2(in_1_2), .in_1_3(in_1_3)
    );

    opt_model u_opt (
        .clk(clk),
        .rst_n(!rst),   // keep DUT interface if it expects rst_n
        .enable(enable),
        .in_0_0(in_0_0), .in_0_1(in_0_1), .in_0_2(in_0_2), .in_0_3(in_0_3),
        .in_1_0(in_1_0), .in_1_1(in_1_1), .in_1_2(in_1_2), .in_1_3(in_1_3),
        .out(out_opt)
    );

    unopt_model u_ref (
        .clk(clk),
        .rst_n(!rst),   // keep DUT interface if it expects rst_n
        .enable(enable),
        .in_0_0(in_0_0), .in_0_1(in_0_1), .in_0_2(in_0_2), .in_0_3(in_0_3),
        .in_1_0(in_1_0), .in_1_1(in_1_1), .in_1_2(in_1_2), .in_1_3(in_1_3),
        .out(out_ref)
    );

    stimulus_control_fsm #(
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES),
        .TOTAL_VECTORS(TOTAL_VECTORS)
    ) fsm (
        .clk(clk),
        .rst(rst),
        .tb_match(tb_match),

        .enable(enable),
        .in_0_0(in_0_0), .in_0_1(in_0_1), .in_0_2(in_0_2), .in_0_3(in_0_3),
        .in_1_0(in_1_0), .in_1_1(in_1_1), .in_1_2(in_1_2), .in_1_3(in_1_3),
        .out_opt(out_opt),
        .out_ref(out_ref),

        .load_new(load_new),
        .state(state),

        .test_vector(test_vector),
        .wait_cycles(wait_cycles),
        .errors(errors),
        .total_cycles(total_cycles),

        .done(done)
    );

    // ---------------------------
    // Logging (same style as your reference TB)
    // ---------------------------
    always @(posedge clk) begin
        if (!rst) begin
            if (state == LOAD_VECTOR) begin
                $display("Time=%0t | Loading test vector %0d",
                         $time, test_vector);
            end

            if (state == WAIT_MATCH && wait_cycles == 0) begin
                $display("Time=%0t | Vector %0d applied | enable=%b | in_0=[%0d,%0d,%0d,%0d] | in_1=[%0d,%0d,%0d,%0d]",
                         $time, test_vector, enable,
                         in_0_0, in_0_1, in_0_2, in_0_3,
                         in_1_0, in_1_1, in_1_2, in_1_3);
            end

            if (state == WAIT_MATCH && tb_match) begin
                $display("Time=%0t | Vector %0d | enable=%b | in_0=[%0d,%0d,%0d,%0d] | in_1=[%0d,%0d,%0d,%0d] | out_opt=%0d | out_ref=%0d | MATCH after %0d cycles",
                         $time, test_vector, enable,
                         in_0_0, in_0_1, in_0_2, in_0_3,
                         in_1_0, in_1_1, in_1_2, in_1_3,
                         out_opt, out_ref, wait_cycles);
            end

            if (state == WAIT_MATCH && !tb_match && wait_cycles >= MAX_WAIT_CYCLES) begin
                $display("Time=%0t | Vector %0d | enable=%b | in_0=[%0d,%0d,%0d,%0d] | in_1=[%0d,%0d,%0d,%0d] | out_opt=%0d | out_ref=%0d | TIMEOUT after %0d cycles",
                         $time, test_vector, enable,
                         in_0_0, in_0_1, in_0_2, in_0_3,
                         in_1_0, in_1_1, in_1_2, in_1_3,
                         out_opt, out_ref, wait_cycles);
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
