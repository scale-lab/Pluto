// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen #(parameter WIDTH=32) (
    input  wire                 clk,
    input  wire                 load_new,  
    output reg  [WIDTH-1:0]     a,
    output reg  [WIDTH-1:0]     b
);

    task gen_sm(output [WIDTH-1:0] x);
        reg                 sgn;
        reg [WIDTH-2:0]     mag;
        reg [63:0]          rnd64; 
        begin
            sgn   = $random;            
            rnd64 = { $random, $random };  
            mag   = rnd64[WIDTH-2:0];     
            if (mag == { (WIDTH-1){1'b0} })  
                sgn = 1'b0;
            x = {sgn, mag};
        end
    endtask

    initial begin
        a = {WIDTH{1'b0}};
        b = {WIDTH{1'b0}};
    end

    always @(posedge clk) begin
        if (load_new) begin
            gen_sm(a);
            gen_sm(b);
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

    localparam N                = 32;
    localparam MAX_WAIT_CYCLES  = 2;   
    localparam TOTAL_VECTORS    = 200;

    wire [N-1:0] a, b;
    wire [N-1:0] c_opt, c_ref;

    reg  load_new = 0;

    integer errors = 0;
    integer test_vector = 0;
    integer wait_cycles = 0;
    integer total_cycles = 0;

    localparam IDLE        = 2'b00;
    localparam LOAD_VECTOR = 2'b01;
    localparam WAIT_MATCH  = 2'b10;
    localparam VECTOR_DONE = 2'b11;

    reg [1:0] state = IDLE, next_state;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst, a, b, c_opt, c_ref, state, test_vector, wait_cycles);
    end

    wire tb_match = (c_opt === c_ref);

    stimulus_gen #(N) stim (
        .clk     (clk),
        .load_new(load_new),
        .a       (a),
        .b       (b)
    );

    opt_model #(.Q(15), .N(N)) dut_opt (
        .a(a), .b(b), .c(c_opt)
    );

    unopt_model  dut_ref (
        .a(a), .b(b), .c(c_ref)
    );

    always @(*) begin
        next_state = state;
        case (state)
            IDLE:
                if (!rst && test_vector < TOTAL_VECTORS)
                    next_state = LOAD_VECTOR;

            LOAD_VECTOR:
                next_state = WAIT_MATCH;

            WAIT_MATCH:
                if (tb_match)                               next_state = VECTOR_DONE;
                else if (wait_cycles >= MAX_WAIT_CYCLES)    next_state = VECTOR_DONE;

            VECTOR_DONE:
                if (test_vector < TOTAL_VECTORS)            next_state = LOAD_VECTOR;
                else                                         next_state = IDLE;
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
                    $display("Time=%0t | Load vec %0d | a=%h b=%h",
                             $time, test_vector + 1, a, b);
                end

                WAIT_MATCH: begin
                    load_new    <= 0;   
                    wait_cycles <= wait_cycles + 1;

                    if (tb_match) begin
                        $display("Time=%0t | Vec %0d | a=%h b=%h | opt=%h ref=%h | MATCH",
                                 $time, test_vector, a, b, c_opt, c_ref);
                    end else if (wait_cycles >= MAX_WAIT_CYCLES) begin
                        $display("Time=%0t | Vec %0d | a=%h b=%h | opt=%h ref=%h | TIMEOUT/FAIL",
                                 $time, test_vector, a, b, c_opt, c_ref);
                        errors <= errors + 1;
                    end
                end

                VECTOR_DONE: begin
                    if (test_vector >= TOTAL_VECTORS) begin
                        $display("=====================================");
                        $display("Simulation completed.");
                        $display("Total vectors: %0d", TOTAL_VECTORS);
                        $display("Failed vectors: %0d", errors);
                        $display("Total mismatches: %1d out of %1d samples", errors, TOTAL_VECTORS);
                        $display("Success rate: %0.1f%%",
                                 (TOTAL_VECTORS - errors) * 100.0 / TOTAL_VECTORS);
                        $display("Total cycles: %0d", total_cycles);
                        $display("Finished at %0d ps", $time);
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
        $display("Completed %0d / %0d vectors; failures=%0d",
                 test_vector, TOTAL_VECTORS, errors);
        $finish();
    end

endmodule
