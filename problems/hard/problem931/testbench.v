// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen_counter (
    input  wire       clk,
    input  wire       rst,
    input  wire       load_new,

    output reg        LOAD,
    output reg [2:0]  LOAD_VAL,
    output reg        UP_DOWN,
    output reg        CARRY_IN
);
    initial begin
        LOAD     = 1'b0;
        LOAD_VAL = 3'b000;
        UP_DOWN  = 1'b0;
        CARRY_IN = 1'b0;
    end

    always @(posedge clk) begin
        if (rst) begin
            LOAD     <= 1'b0;
            LOAD_VAL <= 3'b000;
            UP_DOWN  <= 1'b0;
            CARRY_IN <= 1'b0;
        end else if (load_new) begin
            LOAD     <= ($random % 4 == 0);
            LOAD_VAL <= $random;
            UP_DOWN  <= $random;
            CARRY_IN <= $random;
        end
    end
endmodule


module stimulus_control_fsm_counter #(
    parameter integer MAX_WAIT_CYCLES = 50,
    parameter integer TOTAL_VECTORS   = 200
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       tb_match,

    input  wire       LOAD_s,
    input  wire [2:0] LOAD_VAL_s,
    input  wire       UP_DOWN_s,
    input  wire       CARRY_IN_s,
    input  wire [2:0] Q_opt,
    input  wire [2:0] Q_ref,

    output reg        load_new,
    output reg [1:0]  state,

    output reg [31:0] test_vector,
    output reg [31:0] wait_cycles,
    output reg [31:0] errors,
    output reg [31:0] total_cycles,

    output reg        done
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



module tb_counter;

    reg clk = 0;
    initial forever #5 clk = ~clk;

    reg rst = 1;
    initial begin
        repeat (3) @(posedge clk);
        rst = 0;
    end

    localparam integer MAX_WAIT_CYCLES = 50;
    localparam integer TOTAL_VECTORS   = 200;

    wire load_new;

    wire       LOAD_rand;
    wire [2:0] LOAD_VAL_rand;
    wire       UP_DOWN_rand;
    wire       CARRY_IN_rand;

    reg        LOAD;
    reg [2:0]  LOAD_VAL;
    reg        UP_DOWN;
    reg        CARRY_IN;

    wire [2:0] Q_opt, Q_ref;

    stimulus_gen_counter stim (
        .clk(clk),
        .rst(rst),
        .load_new(load_new),
        .LOAD(LOAD_rand),
        .LOAD_VAL(LOAD_VAL_rand),
        .UP_DOWN(UP_DOWN_rand),
        .CARRY_IN(CARRY_IN_rand)
    );

    opt_model   uut_opt   (
        .CLK(clk),
        .LOAD(LOAD),
        .LOAD_VAL(LOAD_VAL),
        .UP_DOWN(UP_DOWN),
        .CARRY_IN(CARRY_IN),
        .Q(Q_opt)
    );

    unopt_model uut_ref (
        .CLK(clk),
        .LOAD(LOAD),
        .LOAD_VAL(LOAD_VAL),
        .UP_DOWN(UP_DOWN),
        .CARRY_IN(CARRY_IN),
        .Q(Q_ref)
    );

    wire tb_match = (Q_opt === Q_ref);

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

    stimulus_control_fsm_counter #(
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES),
        .TOTAL_VECTORS(TOTAL_VECTORS)
    ) fsm (
        .clk(clk),
        .rst(rst),
        .tb_match(tb_match),

        .LOAD_s(LOAD),
        .LOAD_VAL_s(LOAD_VAL),
        .UP_DOWN_s(UP_DOWN),
        .CARRY_IN_s(CARRY_IN),
        .Q_opt(Q_opt),
        .Q_ref(Q_ref),

        .load_new(load_new),
        .state(state),

        .test_vector(test_vector),
        .wait_cycles(wait_cycles),
        .errors(errors),
        .total_cycles(total_cycles),

        .done(done)
    );

    
    always @(posedge clk) begin
        if (rst) begin
            LOAD     <= 1'b0;
            LOAD_VAL <= 3'b000;
            UP_DOWN  <= 1'b0;
            CARRY_IN <= 1'b0;
        end else if (state == WAIT_MATCH && wait_cycles == 0) begin
            if (test_vector == 1) begin
                LOAD     <= 1'b1;
                LOAD_VAL <= 3'b101;
                UP_DOWN  <= 1'b0;
                CARRY_IN <= 1'b0;
            end else begin
                LOAD     <= LOAD_rand;
                LOAD_VAL <= LOAD_VAL_rand;
                UP_DOWN  <= UP_DOWN_rand;
                CARRY_IN <= CARRY_IN_rand;
            end
        end
    end

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst, load_new,
                  state, test_vector, wait_cycles, errors, total_cycles, done,
                  LOAD, LOAD_VAL, UP_DOWN, CARRY_IN,
                  Q_opt, Q_ref);
    end


    always @(posedge clk) begin
        if (!rst) begin
            if (state == LOAD_VECTOR) begin
                $display("Time=%0t | Loading test vector %0d", $time, test_vector);
            end

            if (state == WAIT_MATCH && wait_cycles == 0) begin
                $display("Time=%0t | Vector %0d applied | LOAD=%0b LOAD_VAL=%0h UP_DOWN=%0b CARRY_IN=%0b",
                         $time, test_vector, LOAD, LOAD_VAL, UP_DOWN, CARRY_IN);
            end

            if (state == WAIT_MATCH && tb_match) begin
                $display("Time=%0t | Vector %0d | LOAD=%0b LOAD_VAL=%0h UP_DOWN=%0b CARRY_IN=%0b | opt_Q=%0b | ref_Q=%0b | MATCH after %0d cycles",
                         $time, test_vector, LOAD, LOAD_VAL, UP_DOWN, CARRY_IN, Q_opt, Q_ref, wait_cycles);
            end

            if (state == WAIT_MATCH && !tb_match && wait_cycles >= MAX_WAIT_CYCLES) begin
                $display("Time=%0t | Vector %0d | LOAD=%0b LOAD_VAL=%0h UP_DOWN=%0b CARRY_IN=%0b | opt_Q=%0b | ref_Q=%0b | TIMEOUT after %0d cycles",
                         $time, test_vector, LOAD, LOAD_VAL, UP_DOWN, CARRY_IN, Q_opt, Q_ref, wait_cycles);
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
