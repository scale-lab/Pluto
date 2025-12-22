// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen4 #(parameter WIDTH=16) (
    input  wire                 clk,
    input  wire                 load_new, 
    output reg  [WIDTH-1:0]     a,
    output reg  [WIDTH-1:0]     b,
    output reg  [WIDTH-1:0]     c,
    output reg  [WIDTH-1:0]     d
);
    initial begin
        a = '0; b = '0; c = '0; d = '0;
    end

    always @(posedge clk) begin
        if (load_new) begin
            a <= $urandom;
            b <= $urandom;
            c <= $urandom;
            d <= $urandom;
        end
    end
endmodule


module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk; 

    reg resetn = 0;
    initial begin
        #12 resetn = 1;
    end

    parameter W               = 16;
    parameter OUT_WIDTH       = 2*W;
    parameter MAX_WAIT_CYCLES = 50;   
    parameter TOTAL_VECTORS   = 200;  

    wire [W-1:0]       a, b, c, d;
    wire [OUT_WIDTH-1:0] out_opt, out_unopt;

    reg  load_new = 0;

    integer errors       = 0;
    integer test_vector  = 0;
    integer wait_cycles  = 0;
    integer total_cycles = 0;

    localparam IDLE        = 2'b00;
    localparam LOAD_VECTOR = 2'b01;
    localparam WAIT_MATCH  = 2'b10;
    localparam VECTOR_DONE = 2'b11;

    reg [1:0] state = IDLE;
    reg [1:0] next_state;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, a, b, c, d, out_opt, out_unopt, state, test_vector, wait_cycles);
    end

    wire tb_match = (out_opt === out_unopt);

    stimulus_gen4 #(W) stim (
        .clk(clk),
        .load_new(load_new),
        .a(a), .b(b), .c(c), .d(d)
    );

    opt_model  #(W) opt (
        .clk(clk),
        .resetn(resetn),
        .a(a), .b(b), .c(c), .d(d),
        .y(out_opt)
    );

    unopt_model #(W) unopt (
        .clk(clk),
        .resetn(resetn),
        .a(a), .b(b), .c(c), .d(d),
        .y(out_unopt)
    );

    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (resetn && test_vector < TOTAL_VECTORS)
                    next_state = LOAD_VECTOR;
            end

            LOAD_VECTOR: begin
                next_state = WAIT_MATCH;
            end

            WAIT_MATCH: begin
                if (tb_match)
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
        if (!resetn) begin
            state        <= IDLE;
            test_vector  <= 0;
            wait_cycles  <= 0;
            errors       <= 0;
            load_new     <= 0;
            total_cycles <= 0;
        end else begin
            state        <= next_state;
            total_cycles <= total_cycles + 1;

            case (state)
                IDLE: begin
                    wait_cycles <= 0;
                    load_new    <= 0;
                end

                LOAD_VECTOR: begin
                    load_new    <= 1;
                    wait_cycles <= 0;
                    test_vector <= test_vector + 1;
                    $display("Time=%0t | Loading test vector %0d | a=%h b=%h c=%h d=%h",
                             $time, test_vector + 1, a, b, c, d);
                end

                WAIT_MATCH: begin
                    load_new    <= 0;
                    wait_cycles <= wait_cycles + 1;

                    if (tb_match) begin
                        $display("Time=%0t | Vector %0d | a=%h b=%h c=%h d=%h | opt=%h | unopt=%h | MATCH after %0d cycles",
                                 $time, test_vector, a, b, c, d, out_opt, out_unopt, wait_cycles);
                    end else if (wait_cycles >= MAX_WAIT_CYCLES) begin
                        $display("Time=%0t | Vector %0d | a=%h b=%h c=%h d=%h | opt=%h | unopt=%h | TIMEOUT after %0d cycles",
                                 $time, test_vector, a, b, c, d, out_opt, out_unopt, wait_cycles);
                        errors <= errors + 1;
                    end
                end

                VECTOR_DONE: begin
                    if (test_vector >= TOTAL_VECTORS) begin
                        $display("=====================================");
                        $display("Simulation completed.");
                        $display("Total mismatches: %1d out of %1d samples", errors, TOTAL_VECTORS);
                        $display("Simulation finished at %0d ps", $time);
                        $display("=====================================");
                        $finish;
                    end
                end
            endcase
        end
    end

    initial begin
    #10000000
        $display("GLOBAL TIMEOUT - Simulation took too long");
        $display("Completed %0d out of %0d vectors", test_vector, TOTAL_VECTORS);
        $display("Failed vectors: %0d", errors);
        $finish();
    end

endmodule
