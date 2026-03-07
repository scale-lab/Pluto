// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps / 1 ps


module stimulus_gen #(
    parameter integer TOTAL_VECTORS = 200
)(
    input  wire clk,
    input  wire rst,      
    input  wire load_new,  
    output reg  din
);
    integer i;

    initial begin
        din = 1'b0;
        wait(!rst);

        for (i = 0; i < TOTAL_VECTORS; i = i + 1) begin
            @(posedge clk);
            wait(load_new);
            @(negedge clk) din <= $random;
        end
    end
endmodule


module stimulus_control_fsm #(
    parameter integer MAX_WAIT_CYCLES = 50,
    parameter integer TOTAL_VECTORS   = 200,
    parameter integer WINDOW          = 8
)(
    input  wire clk,
    input  wire rst,       
    input  wire din,

    input  wire ref_pulse,  
    input  wire dut_pulse,

    output reg  load_new,
    output reg  [2:0] state,

    output reg  [31:0] test_vector,
    output reg  [31:0] wait_cycles,
    output reg  [31:0] errors,
    output reg  [31:0] total_cycles,

    output reg         expect_pulse,      
    output reg         done,

    output reg         unexpected_pulse,
    output reg         missing_pulse,

    output reg         din_prev_out
);

    localparam S_IDLE        = 3'd0;
    localparam S_LOAD_VECTOR = 3'd1;
    localparam S_APPLY       = 3'd2; 
    localparam S_WAIT        = 3'd3;
    localparam S_VECTOR_DONE = 3'd4;

    reg [2:0] next_state;

    reg ref_q, dut_q;
    wire ref_evt = ref_pulse & ~ref_q;
    wire dut_evt = dut_pulse & ~dut_q;

    reg din_prev;

    reg seen_ref;
    reg seen_dut;
    reg [31:0] window_cnt;

    wire rise_edge = (din_prev == 1'b0) && (din == 1'b1);

    always @(*) begin
        next_state = state;
        case (state)
            S_IDLE: begin
                if (!rst && test_vector < TOTAL_VECTORS) next_state = S_LOAD_VECTOR;
            end

            S_LOAD_VECTOR: begin
                next_state = S_APPLY;
            end

            S_APPLY: begin
                next_state = S_WAIT;
            end

            S_WAIT: begin
                if (!expect_pulse) begin
                    next_state = S_VECTOR_DONE;
                end else begin
                    if ((seen_ref && seen_dut) ||
                        (window_cnt >= WINDOW) ||
                        (wait_cycles >= MAX_WAIT_CYCLES))
                        next_state = S_VECTOR_DONE;
                end
            end

            S_VECTOR_DONE: begin
                if (test_vector < TOTAL_VECTORS) next_state = S_LOAD_VECTOR;
                else next_state = S_IDLE;
            end

            default: next_state = S_IDLE;
        endcase
    end

    always @(posedge clk) begin
        if (rst) begin
            state        <= S_IDLE;
            test_vector  <= 0;
            wait_cycles  <= 0;
            errors       <= 0;
            total_cycles <= 0;
            load_new     <= 0;
            done         <= 0;

            ref_q        <= 0;
            dut_q        <= 0;

            din_prev     <= 0;
            din_prev_out <= 0;
            expect_pulse <= 0;

            seen_ref     <= 0;
            seen_dut     <= 0;
            window_cnt   <= 0;

            unexpected_pulse <= 0;
            missing_pulse    <= 0;
        end else begin
            unexpected_pulse <= 0;
            missing_pulse    <= 0;

            ref_q <= ref_pulse;
            dut_q <= dut_pulse;

            state        <= next_state;
            total_cycles <= total_cycles + 1;
            done         <= 0;
            load_new     <= 0;

            if (state != next_state) begin
                wait_cycles <= 0;
            end else begin
                wait_cycles <= wait_cycles + 1;
            end

            case (state)
                S_IDLE: begin
                    if (test_vector >= TOTAL_VECTORS) done <= 1;
                end

                S_LOAD_VECTOR: begin
                    load_new    <= 1'b1;
                    test_vector <= test_vector + 1;

                    seen_ref   <= 0;
                    seen_dut   <= 0;
                    window_cnt <= 0;

                    din_prev <= din;
                    din_prev_out <= din;
                end

                S_APPLY: begin
                    expect_pulse <= rise_edge;

                    seen_ref   <= 0;
                    seen_dut   <= 0;
                    window_cnt <= 0;
                end

                S_WAIT: begin
                    if (ref_evt) seen_ref <= 1'b1;
                    if (dut_evt) seen_dut <= 1'b1;

                    if (expect_pulse) window_cnt <= window_cnt + 1;

                    if (!expect_pulse) begin
                        if (ref_evt || dut_evt) begin
                            errors <= errors + 1;
                            unexpected_pulse <= 1'b1;
                        end
                    end else begin
                        if (window_cnt >= WINDOW) begin
                            if (!(seen_ref && seen_dut)) begin
                                errors <= errors + 1;
                                missing_pulse <= 1'b1;
                            end
                        end
                        if (wait_cycles >= MAX_WAIT_CYCLES) begin
                            if (!(seen_ref && seen_dut)) begin
                                errors <= errors + 1;
                                missing_pulse <= 1'b1;
                            end
                        end
                    end
                end

                S_VECTOR_DONE: begin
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
        #200 rst = 1;
        #200 rst = 0;
        #200 rst = 0;
    end

    parameter integer MAX_WAIT_CYCLES = 50;
    parameter integer TOTAL_VECTORS   = 200;
    parameter integer WINDOW          = 8;

    wire din;
    wire dout_opt, dout_unopt;

    wire load_new;
    wire [2:0] state;
    wire [31:0] test_vector;
    wire [31:0] wait_cycles;
    wire [31:0] errors;
    wire [31:0] total_cycles;
    wire expect_pulse;
    wire done;

    wire unexpected_pulse;
    wire missing_pulse;
    wire din_prev_out;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1,
            clk, rst, din, dout_opt, dout_unopt,
            load_new, state, test_vector, wait_cycles,
            errors, total_cycles, expect_pulse, done,
            unexpected_pulse, missing_pulse, din_prev_out
        );
    end

    stimulus_gen #(
        .TOTAL_VECTORS(TOTAL_VECTORS)
    ) stim1 (
        .clk     (clk),
        .rst     (rst),
        .load_new(load_new),
        .din     (din)
    );

    opt_model UUT_opt (
        .clk   (clk),
        .resetn(~rst),
        .din   (din),
        .dout  (dout_opt)
    );

    unopt_model UUT_unopt (
        .clk   (clk),
        .resetn(~rst),
        .din   (din),
        .dout  (dout_unopt)
    );

    stimulus_control_fsm #(
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES),
        .TOTAL_VECTORS  (TOTAL_VECTORS),
        .WINDOW         (WINDOW)
    ) fsm (
        .clk        (clk),
        .rst        (rst),
        .din        (din),
        .ref_pulse  (dout_unopt),
        .dut_pulse  (dout_opt),
        .load_new   (load_new),
        .state      (state),
        .test_vector(test_vector),
        .wait_cycles(wait_cycles),
        .errors     (errors),
        .total_cycles(total_cycles),
        .expect_pulse(expect_pulse),
        .done       (done),
        .unexpected_pulse(unexpected_pulse),
        .missing_pulse(missing_pulse),
        .din_prev_out(din_prev_out)
    );

    localparam S_IDLE        = 3'd0;
    localparam S_LOAD_VECTOR = 3'd1;
    localparam S_APPLY       = 3'd2;
    localparam S_WAIT        = 3'd3;
    localparam S_VECTOR_DONE = 3'd4;

    always @(posedge clk) begin
        if (!rst) begin
            if (state == S_LOAD_VECTOR) begin
                $display("Time=%0t | Loading vector %0d", $time, test_vector);
            end

            if (state == S_APPLY) begin
                $display("Time=%0t | Vector %0d applied | din=%b | din_prev=%b | expect_pulse=%b",
                         $time, test_vector, din, din_prev_out, expect_pulse);
            end

            if (dout_unopt && dout_opt) begin
                $display("Time=%0t | Vector %0d | BOTH pulses same cycle", $time, test_vector);
            end else if (dout_unopt) begin
                $display("Time=%0t | Vector %0d | REF pulse", $time, test_vector);
            end else if (dout_opt) begin
                $display("Time=%0t | Vector %0d | DUT pulse", $time, test_vector);
            end

            if (unexpected_pulse) begin
                $display("Time=%0t | Vector %0d | UNEXPECTED pulse (din_prev=%b din=%b)",
                         $time, test_vector, din_prev_out, din);
            end

            if (missing_pulse) begin
                $display("Time=%0t | Vector %0d | MISSING pulse (expected rising edge) | seen mismatch within WINDOW=%0d",
                         $time, test_vector, WINDOW);
            end

            if (state == S_VECTOR_DONE) begin
                $display("Time=%0t | Vector %0d done (errors so far=%0d)",
                         $time, test_vector, errors);
            end
        end
    end

    always @(posedge clk) begin
        if (!rst && done) $finish;
    end

    initial begin
        #1000000;
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_VECTORS);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
