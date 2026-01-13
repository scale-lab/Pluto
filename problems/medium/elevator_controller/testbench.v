// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps / 1 ps

module stimulus_gen (
    input  wire              clk,
    input  wire              rst,
    input  wire              load_new,
    output reg               up_request,
    output reg               down_request
);
    initial begin
        up_request   = 1'b0;
        down_request = 1'b0;
    end

    reg [31:0] lfsr;
    wire fb = lfsr[31] ^ lfsr[21] ^ lfsr[1] ^ lfsr[0];

    reg [31:0] vec_idx;

    always @(posedge clk) begin
        if (rst) begin
            up_request   <= 1'b0;
            down_request <= 1'b0;
            lfsr         <= 32'h1ACE_B00C;
            vec_idx      <= 32'd0;
        end else if (load_new) begin
            case (vec_idx)
                0: begin up_request <= 0; down_request <= 0; end
                1: begin up_request <= 1; down_request <= 0; end
                2: begin up_request <= 0; down_request <= 0; end
                3: begin up_request <= 0; down_request <= 1; end
                4: begin up_request <= 0; down_request <= 0; end
                5: begin up_request <= 1; down_request <= 1; end
                6: begin up_request <= 0; down_request <= 0; end
                default: begin
                    lfsr         <= {lfsr[30:0], fb};
                    up_request   <= lfsr[0];
                    down_request <= lfsr[1];
                end
            endcase
            vec_idx <= vec_idx + 1;
        end
    end
endmodule


module stimulus_control_fsm #(
    parameter integer MAX_WAIT_CYCLES = 50,
    parameter integer TOTAL_VECTORS   = 200,
    parameter integer STABLE_CYCLES   = 2
)(
    input  wire        clk,
    input  wire        rst,

    input  wire        up_request,
    input  wire        down_request,
    input  wire [1:0]  state_opt,
    input  wire [1:0]  state_ref,

    output reg         load_new,
    output reg  [1:0]  state,

    output reg  [31:0] test_vector,
    output reg  [31:0] wait_cycles,
    output reg  [31:0] errors,
    output reg  [31:0] total_cycles,

    output reg         done,

    output reg         ev_load,
    output reg         ev_applied,
    output reg         ev_match,
    output reg         ev_timeout
);

    localparam IDLE        = 2'b00;
    localparam LOAD_VECTOR = 2'b01;
    localparam WAIT_STABLE = 2'b10;
    localparam VECTOR_DONE = 2'b11;

    reg [1:0] next_state;

    reg [1:0] prev_opt, prev_ref;
    reg [31:0] stable_cnt;

    wire states_equal  = (state_opt === state_ref);
    wire states_stable = (state_opt === prev_opt) && (state_ref === prev_ref);

    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (!rst && test_vector < TOTAL_VECTORS)
                    next_state = LOAD_VECTOR;
            end

            LOAD_VECTOR: begin
                next_state = WAIT_STABLE;
            end

            WAIT_STABLE: begin
                if ((stable_cnt >= STABLE_CYCLES) && states_equal)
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

    always @(posedge clk) begin
        if (rst) begin
            state        <= IDLE;
            test_vector  <= 0;
            wait_cycles  <= 0;
            errors       <= 0;
            load_new     <= 0;
            total_cycles <= 0;
            done         <= 0;

            prev_opt     <= 0;
            prev_ref     <= 0;
            stable_cnt   <= 0;

            ev_load      <= 0;
            ev_applied   <= 0;
            ev_match     <= 0;
            ev_timeout   <= 0;
        end else begin
            state        <= next_state;
            total_cycles <= total_cycles + 1;
            done         <= 0;

            ev_load    <= 0;
            ev_applied <= 0;
            ev_match   <= 0;
            ev_timeout <= 0;

            case (state)
                IDLE: begin
                    load_new    <= 0;
                    wait_cycles <= 0;
                    stable_cnt  <= 0;

                    prev_opt <= state_opt;
                    prev_ref <= state_ref;

                    if (test_vector >= TOTAL_VECTORS) begin
                        done <= 1;
                    end
                end

                LOAD_VECTOR: begin
                    load_new    <= 1;
                    wait_cycles <= 0;
                    stable_cnt  <= 0;

                    prev_opt <= state_opt;
                    prev_ref <= state_ref;

                    test_vector <= test_vector + 1;

                    ev_load <= 1;
                end

                WAIT_STABLE: begin
                    load_new <= 0;

                    if (wait_cycles == 0)
                        ev_applied <= 1;

                    wait_cycles <= wait_cycles + 1;

                    if (states_stable && states_equal)
                        stable_cnt <= stable_cnt + 1;
                    else
                        stable_cnt <= 0;

                    prev_opt <= state_opt;
                    prev_ref <= state_ref;

                    if ((stable_cnt >= STABLE_CYCLES) && states_equal) begin
                        ev_match <= 1;
                    end else if (wait_cycles >= MAX_WAIT_CYCLES) begin
                        ev_timeout <= 1;
                        errors <= errors + 1;
                    end
                end

                VECTOR_DONE: begin
                    load_new   <= 0;
                    stable_cnt <= 0;
                    wait_cycles <= 0;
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
    parameter integer STABLE_CYCLES   = 2;

    wire up_request, down_request;
    wire [1:0] state_opt, state_unopt;

    wire load_new;

    wire [1:0] fsm_state;
    wire [31:0] test_vector;
    wire [31:0] wait_cycles;
    wire [31:0] errors;
    wire [31:0] total_cycles;
    wire done;

    wire ev_load, ev_applied, ev_match, ev_timeout;

    localparam IDLE        = 2'b00;
    localparam LOAD_VECTOR = 2'b01;
    localparam WAIT_STABLE = 2'b10;
    localparam VECTOR_DONE = 2'b11;

    initial begin
        $dumpfile("elevator_wave.vcd");
        $dumpvars(1, clk, rst, load_new, up_request, down_request,
                  state_opt, state_unopt,
                  fsm_state, test_vector, wait_cycles, errors, total_cycles, done);
    end

    stimulus_gen stim (
        .clk(clk),
        .rst(rst),
        .load_new(load_new),
        .up_request(up_request),
        .down_request(down_request)
    );

    opt_model opt_model (
        .clk(clk),
        .reset(rst),
        .up_request(up_request),
        .down_request(down_request),
        .state(state_opt)
    );

    unopt_model unopt_model (
        .clk(clk),
        .reset(rst),
        .up_request(up_request),
        .down_request(down_request),
        .state(state_unopt)
    );

    stimulus_control_fsm #(
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES),
        .TOTAL_VECTORS(TOTAL_VECTORS),
        .STABLE_CYCLES(STABLE_CYCLES)
    ) fsm (
        .clk(clk),
        .rst(rst),

        .up_request(up_request),
        .down_request(down_request),
        .state_opt(state_opt),
        .state_ref(state_unopt),

        .load_new(load_new),
        .state(fsm_state),

        .test_vector(test_vector),
        .wait_cycles(wait_cycles),
        .errors(errors),
        .total_cycles(total_cycles),

        .done(done),

        .ev_load(ev_load),
        .ev_applied(ev_applied),
        .ev_match(ev_match),
        .ev_timeout(ev_timeout)
    );

    always @(posedge clk) begin
        if (!rst) begin
            if (ev_load) begin
                $display("Time=%0t | Loading test vector %0d", $time, test_vector);
            end

            if (ev_applied) begin
                $display("Time=%0t | Vector %0d applied | up=%0b | down=%0b",
                         $time, test_vector, up_request, down_request);
            end

            if (ev_match) begin
                $display("Time=%0t | Vector %0d | up=%0b | down=%0b | opt_state=%0b | ref_state=%0b | MATCH after %0d cycles",
                         $time, test_vector, up_request, down_request, state_opt, state_unopt, wait_cycles);
            end

            if (ev_timeout) begin
                $display("Time=%0t | Vector %0d | up=%0b | down=%0b | opt_state=%0b | ref_state=%0b | TIMEOUT after %0d cycles",
                         $time, test_vector, up_request, down_request, state_opt, state_unopt, wait_cycles);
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
        $display("Simulation finished at %0t ps", $time);
    end

endmodule
