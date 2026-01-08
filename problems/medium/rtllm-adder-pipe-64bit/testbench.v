// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen #(parameter WIDTH=64) (
    input  wire              clk,
    input  wire              load_new,  
    output reg  [WIDTH-1:0]  x
);
    initial x = {WIDTH{1'b0}};

    always @(posedge clk) begin
        if (load_new) begin
            x <= $random;
        end
    end
endmodule


module stimulus_control_fsm #(
    parameter integer WIDTH_A         = 64,
    parameter integer OUT_WIDTH       = 65,
    parameter integer MAX_WAIT_CYCLES = 50,
    parameter integer TOTAL_VECTORS   = 200
)(
    input  wire                   clk,
    input  wire                   rst,
    input  wire [WIDTH_A-1:0]     A,
    input  wire [WIDTH_A-1:0]     B,
    input  wire [OUT_WIDTH-1:0]   out_opt,
    input  wire [OUT_WIDTH-1:0]   out_unopt,
    input  wire                   oen_opt,
    input  wire                   oen_unopt,

    output reg                    load_new,
    output reg [1:0]              state,

    output reg [WIDTH_A-1:0]      A_cap,
    output reg [WIDTH_A-1:0]      B_cap,
    output reg [OUT_WIDTH-1:0]    golden,
    output reg                    opt_done,
    output reg                    unopt_done,

    output reg [31:0]             test_vector,
    output reg [31:0]             wait_cycles,
    output reg [31:0]             errors,
    output reg [31:0]             total_cycles,

    output reg                    done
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
                if ((opt_done && unopt_done) || (wait_cycles >= MAX_WAIT_CYCLES))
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
            A_cap        <= {WIDTH_A{1'b0}};
            B_cap        <= {WIDTH_A{1'b0}};
            golden       <= {OUT_WIDTH{1'b0}};
            opt_done     <= 1'b0;
            unopt_done   <= 1'b0;
            done         <= 1'b0;
        end else begin
            state        <= next_state;
            total_cycles <= total_cycles + 1;
            done         <= 1'b0;

            case (state)
                IDLE: begin
                    wait_cycles <= 0;
                    load_new    <= 0;
                    opt_done    <= 1'b0;
                    unopt_done  <= 1'b0;

                    if (test_vector >= TOTAL_VECTORS) begin
                        done <= 1'b1;
                    end
                end

                LOAD_VECTOR: begin
                    load_new    <= 1;
                    wait_cycles <= 0;
                    opt_done    <= 1'b0;
                    unopt_done  <= 1'b0;
                    test_vector <= test_vector + 1;

                    A_cap  <= A;
                    B_cap  <= B;
                    golden <= {1'b0, A} + {1'b0, B};
                end

                WAIT_MATCH: begin
                    load_new    <= 0;
                    wait_cycles <= wait_cycles + 1;

                    if (oen_opt && !opt_done) begin
                        if (out_opt !== golden) begin
                            errors <= errors + 1;
                        end
                        opt_done <= 1'b1;
                    end

                    if (oen_unopt && !unopt_done) begin
                        if (out_unopt !== golden) begin
                            errors <= errors + 1;
                        end
                        unopt_done <= 1'b1;
                    end

                    if (wait_cycles >= MAX_WAIT_CYCLES && !(opt_done && unopt_done)) begin
                        if (!opt_done || !unopt_done) errors <= errors + 1;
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

    reg rst = 1; 
    initial begin
        #12 rst = 0; 
    end

    localparam WIDTH_A         = 64;
    localparam OUT_WIDTH       = 65;
    localparam MAX_WAIT_CYCLES = 50;
    localparam TOTAL_VECTORS   = 200;

    wire [WIDTH_A-1:0] A, B;
    wire [OUT_WIDTH-1:0] out_opt, out_unopt;
    wire                 oen_opt,  oen_unopt;
    wire                 load_new;

    wire [WIDTH_A-1:0]   A_cap, B_cap;
    wire [OUT_WIDTH-1:0] golden;
    wire                 opt_done, unopt_done;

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
        $dumpvars(1, clk, rst,
                     A, B,
                     out_opt, out_unopt,
                     oen_opt, oen_unopt,
                     state, test_vector, wait_cycles, errors, total_cycles,
                     A_cap, B_cap, golden,
                     opt_done, unopt_done, done);
    end

    stimulus_gen #(WIDTH_A) gen_a (
        .clk(clk),
        .load_new(load_new),
        .x(A)
    );

    stimulus_gen #(WIDTH_A) gen_b (
        .clk(clk),
        .load_new(load_new),
        .x(B)
    );

    opt_model opt (
        .clk   (clk),
        .rst_n (~rst),
        .i_en  (load_new),
        .adda  (A),
        .addb  (B),
        .result(out_opt),
        .o_en  (oen_opt)
    );

    unopt_model unopt (
        .clk   (clk),
        .rst_n (~rst),
        .i_en  (load_new),
        .adda  (A),
        .addb  (B),
        .result(out_unopt),
        .o_en  (oen_unopt)
    );

    stimulus_control_fsm #(
        .WIDTH_A(WIDTH_A),
        .OUT_WIDTH(OUT_WIDTH),
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES),
        .TOTAL_VECTORS(TOTAL_VECTORS)
    ) fsm (
        .clk(clk),
        .rst(rst),
        .A(A),
        .B(B),
        .out_opt(out_opt),
        .out_unopt(out_unopt),
        .oen_opt(oen_opt),
        .oen_unopt(oen_unopt),
        .load_new(load_new),
        .state(state),
        .A_cap(A_cap),
        .B_cap(B_cap),
        .golden(golden),
        .opt_done(opt_done),
        .unopt_done(unopt_done),
        .test_vector(test_vector),
        .wait_cycles(wait_cycles),
        .errors(errors),
        .total_cycles(total_cycles),
        .done(done)
    );

    always @(posedge clk) begin
        if (!rst) begin
            if (state == LOAD_VECTOR) begin
                $display("Time=%0t | Loading vector %0d | A=%016h B=%016h",
                         $time, test_vector, A, B);
            end

            if (state == WAIT_MATCH && oen_opt && !opt_done) begin
                if (out_opt === golden) begin
                    $display("Time=%0t | Vec %0d | OPT  OK | A=%016h B=%016h | {C,S}={%b,%016h} (golden)",
                             $time, test_vector, A_cap, B_cap,
                             out_opt[OUT_WIDTH-1], out_opt[OUT_WIDTH-2:0]);
                end else begin
                    $display("Time=%0t | Vec %0d | OPT  MISMATCH | A=%016h B=%016h | got={%b,%016h} exp={%b,%016h}",
                             $time, test_vector, A_cap, B_cap,
                             out_opt[OUT_WIDTH-1], out_opt[OUT_WIDTH-2:0],
                             golden[OUT_WIDTH-1],  golden[OUT_WIDTH-2:0]);
                end
            end

            if (state == WAIT_MATCH && oen_unopt && !unopt_done) begin
                if (out_unopt === golden) begin
                    $display("Time=%0t | Vec %0d | UNOPT OK | A=%016h B=%016h | {C,S}={%b,%016h} (golden)",
                             $time, test_vector, A_cap, B_cap,
                             out_unopt[OUT_WIDTH-1], out_unopt[OUT_WIDTH-2:0]);
                end else begin
                    $display("Time=%0t | Vec %0d | UNOPT MISMATCH | A=%016h B=%016h | got={%b,%016h} exp={%b,%016h}",
                             $time, test_vector, A_cap, B_cap,
                             out_unopt[OUT_WIDTH-1], out_unopt[OUT_WIDTH-2:0],
                             golden[OUT_WIDTH-1],    golden[OUT_WIDTH-2:0]);
                end
            end

            if (state == WAIT_MATCH && wait_cycles >= MAX_WAIT_CYCLES && !(opt_done && unopt_done)) begin
                $display("Time=%0t | Vec %0d | TIMEOUT after %0d cycles (opt_done=%b unopt_done=%b)",
                         $time, test_vector, wait_cycles, opt_done, unopt_done);
            end
        end
    end

    always @(posedge clk) begin
        if (!rst && done) begin
            $display("Simulation completed.");
            $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_VECTORS);
            $display("Simulation finished at %0d ps", $time);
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
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end
    
endmodule