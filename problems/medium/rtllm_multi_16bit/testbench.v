// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen #(parameter WIDTH=16) (
    input  wire             clk,
    input  wire             load_new,  
    output reg  [WIDTH-1:0] ain,
    output reg  [WIDTH-1:0] bin
);
    initial begin
        ain = {WIDTH{1'b0}};
        bin = {WIDTH{1'b0}};
    end

    always @(posedge clk) begin
        if (load_new) begin
            ain <= $random;
            bin <= $random;
        end
    end
endmodule


module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk; 

    localparam WIDTH           = 16;
    localparam OUT_WIDTH       = 32;
    localparam TOTAL_VECTORS   = 200;
    localparam MAX_WAIT_CYCLES = 200;  

    reg         rst_n = 0;             
    reg         load_new = 0;          
    wire [WIDTH-1:0] ain, bin;
    wire [OUT_WIDTH-1:0] y_opt, y_unopt;
    wire        done_opt, done_unopt;

    reg  start_opt   = 0;
    reg  start_unopt = 0;

    reg got_opt   = 0;
    reg got_unopt = 0;
    reg [OUT_WIDTH-1:0] y_opt_latched, y_unopt_latched;

    integer test_vector  = 0;
    integer errors       = 0;
    integer wait_cycles  = 0;
    integer total_cycles = 0;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst_n, load_new,
                     start_opt, start_unopt,
                     ain, bin,
                     y_opt, y_unopt, done_opt, done_unopt,
                     got_opt, got_unopt, test_vector, wait_cycles);
    end

    stimulus_gen #(WIDTH) stim (
        .clk     (clk),
        .load_new(load_new),
        .ain     (ain),
        .bin     (bin)
    );


    opt_model dut_opt (
        .clk  (clk),
        .rst_n(rst_n),
        .start(start_opt),
        .ain  (ain),
        .bin  (bin),
        .yout (y_opt),
        .done (done_opt)
    );

    unopt_model dut_unopt (
        .clk  (clk),
        .rst_n(rst_n),
        .start(start_unopt),
        .ain  (ain),
        .bin  (bin),
        .yout (y_unopt),
        .done (done_unopt)
    );
    initial begin
        rst_n = 0;
        repeat (3) @(posedge clk);
        rst_n = 1;
    end
    localparam S_IDLE     = 3'd0;
    localparam S_LOAD     = 3'd1;
    localparam S_KICK     = 3'd2;
    localparam S_WAIT     = 3'd3;
    localparam S_EVAL     = 3'd4;
    localparam S_DONE_ALL = 3'd5;

    reg [2:0] state = S_IDLE, next_state;

    always @* begin
        next_state = state;
        case (state)
            S_IDLE: begin
                if (rst_n && test_vector < TOTAL_VECTORS)
                    next_state = S_LOAD;
            end

            S_LOAD: begin
                next_state = S_KICK;
            end

            S_KICK: begin
                next_state = S_WAIT;
            end

            S_WAIT: begin
                if ((got_opt && got_unopt) || (wait_cycles >= MAX_WAIT_CYCLES))
                    next_state = S_EVAL;
            end

            S_EVAL: begin
                if (test_vector >= TOTAL_VECTORS)
                    next_state = S_DONE_ALL;
                else
                    next_state = S_LOAD;
            end

            S_DONE_ALL: begin
                next_state = S_DONE_ALL;
            end
        endcase
    end

    always @(posedge clk) begin
        total_cycles <= total_cycles + 1;

        load_new <= 1'b0;

        case (state)
            S_IDLE: begin
                got_opt      <= 1'b0;
                got_unopt    <= 1'b0;
                wait_cycles  <= 0;
                start_opt    <= 1'b0;
                start_unopt  <= 1'b0;
            end

            S_LOAD: begin
                load_new     <= 1'b1;
                got_opt      <= 1'b0;
                got_unopt    <= 1'b0;
                wait_cycles  <= 0;
                start_opt    <= 1'b0;
                start_unopt  <= 1'b0;
                $display("Time=%0t | Vector %0d | Loading new operands",
                         $time, test_vector+1);
            end

            S_KICK: begin
                start_opt   <= 1'b1;
                start_unopt <= 1'b1;
            end

            S_WAIT: begin
                wait_cycles <= wait_cycles + 1;

                if (done_opt && !got_opt) begin
                    got_opt       <= 1'b1;
                    y_opt_latched <= y_opt;
                    start_opt     <= 1'b0; 
                    $display("Time=%0t | Vector %0d | OPT  done in %0d cycles | y=%08h",
                             $time, test_vector+1, wait_cycles, y_opt);
                end

                if (done_unopt && !got_unopt) begin
                    got_unopt       <= 1'b1;
                    y_unopt_latched <= y_unopt;
                    start_unopt     <= 1'b0; 
                    $display("Time=%0t | Vector %0d | UNOPT done in %0d cycles | y=%08h",
                             $time, test_vector+1, wait_cycles, y_unopt);
                end

                if (wait_cycles >= MAX_WAIT_CYCLES) begin
                    if (!got_opt)   $display("Time=%0t | Vector %0d | OPT TIMEOUT after %0d cycles",
                                             $time, test_vector+1, wait_cycles);
                    if (!got_unopt) $display("Time=%0t | Vector %0d | UNOPT TIMEOUT after %0d cycles",
                                             $time, test_vector+1, wait_cycles);
                    start_opt   <= 1'b0;
                    start_unopt <= 1'b0;
                end
            end

            S_EVAL: begin
                if (got_opt && got_unopt) begin
                    if (y_opt_latched === y_unopt_latched) begin
                        $display("Time=%0t | Vector %0d | MATCH | y=%08h",
                                 $time, test_vector+1, y_opt_latched);
                    end else begin
                        errors <= errors + 1;
                        $display("Time=%0t | Vector %0d | MISMATCH | opt=%08h unopt=%08h",
                                 $time, test_vector+1, y_opt_latched, y_unopt_latched);
                    end
                end else begin
                    errors <= errors + 1;
                    $display("Time=%0t | Vector %0d | TIMEOUT -> counted as failure",
                             $time, test_vector+1);
                end

                test_vector <= test_vector + 1;
                got_opt     <= 1'b0;
                got_unopt   <= 1'b0;
                wait_cycles <= 0;
            end

            S_DONE_ALL: begin
                $display("=====================================");
                $display("Simulation completed.");
                $display("Total vectors     : %0d", TOTAL_VECTORS);
                $display("Failed vectors    : %0d", errors);
                $display("Success rate      : %0.1f%%",
                         (TOTAL_VECTORS - errors) * 100.0 / TOTAL_VECTORS);
                $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_VECTORS);
                $display("Total sim cycles  : %0d", total_cycles);
                $display("Finished at       : %0t ps", $time);
                $display("=====================================");
                $finish;
            end
        endcase

        if (!rst_n) begin
            state        <= S_IDLE;
            test_vector  <= 0;
            errors       <= 0;
            wait_cycles  <= 0;
            total_cycles <= 0;
            start_opt    <= 1'b0;
            start_unopt  <= 1'b0;
            got_opt      <= 1'b0;
            got_unopt    <= 1'b0;
        end else begin
            state <= next_state;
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
