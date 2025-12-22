// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen_counter (
    input  wire       clk,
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
        if (load_new) begin
            LOAD     <= ($random % 4 == 0);
            LOAD_VAL <= $random;
            UP_DOWN  <= $random;
            CARRY_IN <= $random;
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

    localparam MAX_WAIT_CYCLES = 50;   
    localparam TOTAL_VECTORS   = 200;  

    reg        load_new = 0;

    wire       LOAD_rand;
    wire [2:0] LOAD_VAL_rand;
    wire       UP_DOWN_rand;
    wire       CARRY_IN_rand;

    reg        LOAD;
    reg [2:0]  LOAD_VAL;
    reg        UP_DOWN;
    reg        CARRY_IN;

    wire [2:0] Q_opt, Q_unopt;

    stimulus_gen_counter stim (
        .clk(clk),
        .load_new(load_new),
        .LOAD(LOAD_rand),
        .LOAD_VAL(LOAD_VAL_rand),
        .UP_DOWN(UP_DOWN_rand),
        .CARRY_IN(CARRY_IN_rand)
    );

    opt_model   uut_opt   (.CLK(clk), .LOAD(LOAD), .LOAD_VAL(LOAD_VAL),
                           .UP_DOWN(UP_DOWN), .CARRY_IN(CARRY_IN), .Q(Q_opt));

    unopt_model uut_unopt (.CLK(clk), .LOAD(LOAD), .LOAD_VAL(LOAD_VAL),
                           .UP_DOWN(UP_DOWN), .CARRY_IN(CARRY_IN), .Q(Q_unopt));

    wire tb_match = (Q_opt === Q_unopt);

    typedef enum reg [1:0] { IDLE=2'b00, LOAD_VECTOR=2'b01, WAIT_MATCH=2'b10, VECTOR_DONE=2'b11 } state_t;
    state_t state, next_state;

    integer errors       = 0;
    integer test_vector  = 0;
    integer wait_cycles  = 0;
    integer total_cycles = 0;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst, state, test_vector, wait_cycles,
                     LOAD, LOAD_VAL, UP_DOWN, CARRY_IN,
                     Q_opt, Q_unopt);
    end

   always @(*) begin
        next_state = state;
        case (state)
            IDLE:        if (!rst && (test_vector < TOTAL_VECTORS)) next_state = LOAD_VECTOR;
            LOAD_VECTOR: next_state = WAIT_MATCH;
            WAIT_MATCH:  if (tb_match || (wait_cycles >= MAX_WAIT_CYCLES))
                             next_state = VECTOR_DONE;
            VECTOR_DONE: if (test_vector < TOTAL_VECTORS)
                             next_state = LOAD_VECTOR;
                         else
                             next_state = IDLE;
        endcase
    end


    always @(posedge clk) begin
        total_cycles <= total_cycles + 1;

        if (rst) begin
            state        <= IDLE;
            test_vector  <= 0;
            wait_cycles  <= 0;
            errors       <= 0;
            load_new     <= 0;
        end else begin
            state <= next_state;

            case (state)
                IDLE: begin
                    load_new    <= 0;
                    wait_cycles <= 0;
                end

                LOAD_VECTOR: begin
                    load_new    <= 1;
                    wait_cycles <= 0;
                    test_vector <= test_vector + 1;
                    $display("Time=%0t | Loading vector %0d", $time, test_vector + 1);
                end

                WAIT_MATCH: begin
                    load_new    <= 0;
                    wait_cycles <= wait_cycles + 1;

                    if (wait_cycles == 0) begin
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
                        $display("  Applied: LOAD=%0b LOAD_VAL=%0h UP_DOWN=%0b CARRY_IN=%0b",
                                 LOAD, LOAD_VAL, UP_DOWN, CARRY_IN);
                    end

                    if (tb_match) begin
                        $display("Time=%0t | Vec %0d | MATCH after %0d cycles | Q=%b",
                                  $time, test_vector, wait_cycles, Q_opt);
                    end else if (wait_cycles >= MAX_WAIT_CYCLES) begin
                        $display("Time=%0t | Vec %0d | TIMEOUT after %0d cycles | opt=%b unopt=%b",
                                  $time, test_vector, wait_cycles, Q_opt, Q_unopt);
                        errors <= errors + 1;
                    end
                end

                VECTOR_DONE: begin
                    if (test_vector >= TOTAL_VECTORS) begin
                        $display("=====================================");
                        $display("Simulation completed.");
                        $display("Total test vectors: %0d", TOTAL_VECTORS);
                        $display("Failures (timeouts): %0d", errors);
                        $display("Total mismatches: %1d out of %1d samples",  errors, TOTAL_VECTORS);
                        $display("Success rate: %0.1f%%",
                                 (TOTAL_VECTORS - errors) * 100.0 / TOTAL_VECTORS);
                        $display("Total simulation cycles: %0d", total_cycles);
                        $display("Finished at %0t ps", $time);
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
        $display("Completed %0d / %0d vectors", test_vector, TOTAL_VECTORS);
        $display("Failures so far: %0d", errors);
        $finish;
    end

endmodule
