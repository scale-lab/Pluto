// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen #(parameter WIDTH=1) (
    input  wire              clk,
    input  wire              load_new,  
    output reg  [WIDTH-1:0] x
);
    initial x = {WIDTH{1'b0}};

    always @(posedge clk) begin
        if (load_new) begin
            x <= $random;
        end
    end
endmodule


module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk; 

    reg rst_n = 0;
    initial begin
        repeat (3) @(posedge clk);
        rst_n = 1;
    end

    localparam WIDTH           = 1;  
    localparam OUT_WIDTH       = 1;  
    localparam MAX_WAIT_CYCLES = 50;  
    localparam TOTAL_VECTORS   = 200;

    wire [WIDTH-1:0] x_rand;
    reg              data_in;       
    wire             out_opt, out_unopt;

    reg  load_new = 0;
    integer errors = 0;
    integer test_vector = 0;
    integer wait_cycles = 0;
    integer total_cycles = 0;

    localparam IDLE         = 2'b00;
    localparam LOAD_VECTOR  = 2'b01;
    localparam WAIT_MATCH   = 2'b10;
    localparam VECTOR_DONE  = 2'b11;

    reg [1:0] state = IDLE, next_state;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst_n, data_in, out_opt, out_unopt, state, test_vector, wait_cycles);
    end

    stimulus_gen #(WIDTH) stim (
        .clk      (clk),
        .load_new (load_new),
        .x        (x_rand)
    );

    opt_model opt (
        .clk      (clk),
        .rst_n    (rst_n),
        .data_in  (data_in),
        .data_out (out_opt)
    );

    unopt_model unopt (
        .clk      (clk),
        .rst_n    (rst_n),
        .data_in  (data_in),
        .data_out (out_unopt)
    );

    reg prev_opt = 1'b0, prev_unopt = 1'b0;

    reg hit_opt   = 1'b0;
    reg hit_unopt = 1'b0;

    wire tb_match = hit_opt & hit_unopt;

    reg        inject = 1'b0;
    reg [1:0]  inject_cnt = 2'd0; 
    always @(*) begin
        if (inject) begin
            case (inject_cnt)
                2'd0: data_in = 1'b0;
                2'd1: data_in = 1'b1;
                2'd2: data_in = 1'b0;
                default: data_in = x_rand[0];
            endcase
        end else begin
            data_in = x_rand[0];
        end
    end

    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (rst_n && test_vector < TOTAL_VECTORS)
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
        if (!rst_n) begin
            state        <= IDLE;
            test_vector  <= 0;
            wait_cycles  <= 0;
            errors       <= 0;
            load_new     <= 0;
            total_cycles <= 0;

            inject       <= 1'b0;
            inject_cnt   <= 2'd0;

            hit_opt      <= 1'b0;
            hit_unopt    <= 1'b0;
            prev_opt     <= 1'b0;
            prev_unopt   <= 1'b0;
        end else begin
            state        <= next_state;
            total_cycles <= total_cycles + 1;

            if (out_opt  & ~prev_opt)   hit_opt   <= 1'b1;
            if (out_unopt & ~prev_unopt) hit_unopt <= 1'b1;
            prev_opt   <= out_opt;
            prev_unopt <= out_unopt;

            case (state)
                IDLE: begin
                    wait_cycles <= 0;
                    load_new    <= 0;
                    inject      <= 1'b0;
                    inject_cnt  <= 2'd0;
                end

                LOAD_VECTOR: begin
                    load_new     <= 1'b1;       
                    wait_cycles  <= 0;
                    test_vector  <= test_vector + 1;

                    hit_opt      <= 1'b0;
                    hit_unopt    <= 1'b0;

                    inject       <= 1'b1;
                    inject_cnt   <= 2'd0;

                    $display("Time=%0t | Loading test vector %0d | (inject 010)", 
                             $time, test_vector + 1);
                end

                WAIT_MATCH: begin
                    load_new    <= 1'b0;
                    wait_cycles <= wait_cycles + 1;

                    if (inject) begin
                        if (inject_cnt == 2'd2) begin
                            inject     <= 1'b0; 
                            inject_cnt <= 2'd0;
                        end else begin
                            inject_cnt <= inject_cnt + 1'b1;
                        end
                    end

                    $display("Time=%0t | Vec=%0d | din=%0b | opt=%0b unpt=%0b | hits(opt,unpt)=(%0b,%0b) | wait=%0d%s",
                             $time, test_vector, data_in, out_opt, out_unopt,
                             hit_opt, hit_unopt, wait_cycles,
                             tb_match ? " | MATCH" :
                             (wait_cycles>=MAX_WAIT_CYCLES ? " | TIMEOUT" : ""));

                    if (!tb_match && wait_cycles >= MAX_WAIT_CYCLES) begin
                        errors <= errors + 1;
                    end
                end

                VECTOR_DONE: begin
                    load_new   <= 1'b0;
                    wait_cycles<= 0;
                end
            endcase

            if (state == VECTOR_DONE && test_vector >= TOTAL_VECTORS) begin
                $display("=====================================");
                $display("Simulation completed.");
                $display("Total test vectors: %0d", TOTAL_VECTORS);
                $display("Failed vectors (no matching pulses within %0d cycles): %0d",
                         MAX_WAIT_CYCLES, errors);
                $display("Success rate: %0.1f%%", (TOTAL_VECTORS - errors) * 100.0 / TOTAL_VECTORS);
                $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_VECTORS);
                $display("Total simulation cycles: %0d", total_cycles);
                $display("Simulation finished at %0d ps", $time);
                $display("=====================================");
                $finish;
            end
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
