// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen #(parameter WIDTH=64) (
    input  wire                 clk,
    input  wire                 load_new,   
    output reg  [WIDTH-1:0]     A,
    output reg  [WIDTH-1:0]     B
);
    initial begin
        A = {WIDTH{1'b0}};
        B = {WIDTH{1'b0}};
    end

    always @(posedge clk) begin
        if (load_new) begin
            A <= { $random, $random };  
            B <= { $random, $random };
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
    localparam WIDTH           = 64;
    localparam OUT_WIDTH       = 64;
    localparam MAX_WAIT_CYCLES = 2;   
    localparam TOTAL_VECTORS   = 200;

    wire [WIDTH-1:0] A, B;

    wire [OUT_WIDTH-1:0] result_opt;
    wire                 overflow_opt;

    wire [OUT_WIDTH-1:0] result_unopt;
    wire                 overflow_unopt;

    reg load_new = 0;

    integer errors = 0;
    integer test_vector = 0;
    integer wait_cycles = 0;
    integer total_cycles = 0;
    localparam IDLE        = 2'b00;
    localparam LOAD_VECTOR = 2'b01;
    localparam WAIT_MATCH  = 2'b10;
    localparam VECTOR_DONE = 2'b11;

    reg [1:0] state = IDLE;
    reg [1:0] next_state;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst, A, B,
                     result_opt, overflow_opt,
                     result_unopt, overflow_unopt,
                     state, test_vector, wait_cycles);
    end

    wire tb_match;
    assign tb_match = (result_opt   === result_unopt) &&
                      (overflow_opt === overflow_unopt);

    stimulus_gen #(WIDTH) stim (
        .clk     (clk),
        .load_new(load_new),
        .A       (A),
        .B       (B)
    );

    opt_model dut_opt (
        .A       (A),
        .B       (B),
        .result  (result_opt),
        .overflow(overflow_opt)
    );
    unopt_model  dut_unopt (
        .A       (A),
        .B       (B),
        .result  (result_unopt),
        .overflow(overflow_unopt)
    );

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
        if (rst) begin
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
                    $display("Time=%0t | Loading test vector %0d | A=%016h B=%016h",
                             $time, test_vector + 1, A, B);
                end

                WAIT_MATCH: begin
                    load_new    <= 0; 
                    wait_cycles <= wait_cycles + 1;

                    if (tb_match) begin
                        $display("Time=%0t | Vector %0d",
                                 $time, test_vector);
                        $display("  opt : result=%016h overflow=%b",
                                 result_opt, overflow_opt);
                        $display("  ref : result=%016h overflow=%b",
                                 result_unopt, overflow_unopt);
                        $display("  MATCH after %0d cycles", wait_cycles);
                    end else if (wait_cycles >= MAX_WAIT_CYCLES) begin
                        $display("Time=%0t | Vector %0d",
                                 $time, test_vector);
                        $display("  opt : result=%016h overflow=%b",
                                 result_opt, overflow_opt);
                        $display("  ref : result=%016h overflow=%b",
                                 result_unopt, overflow_unopt);
                        $display("  TIMEOUT after %0d cycles -> count as failure",
                                 wait_cycles);
                        errors <= errors + 1;
                    end
                end

                VECTOR_DONE: begin
                    if (test_vector >= TOTAL_VECTORS) begin
                        $display("=====================================");
                        $display("Simulation completed.");
                        $display("Total test vectors: %0d", TOTAL_VECTORS);
                        $display("Failed vectors (timeouts/mismatches): %0d", errors);
                        $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_VECTORS);
                        $display("Success rate: %0.1f%%",
                                 (TOTAL_VECTORS - errors) * 100.0 / TOTAL_VECTORS);
                        $display("Total simulation cycles: %0d", total_cycles);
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

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
