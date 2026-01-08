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


module stimulus_control_fsm #(
    parameter integer WIDTH           = 16,
    parameter integer OUT_WIDTH       = 32,
    parameter integer MAX_WAIT_CYCLES = 200,
    parameter integer TOTAL_VECTORS   = 200
)(
    input  wire                   clk,
    input  wire                   rst_n,
    input  wire [WIDTH-1:0]       ain,
    input  wire [WIDTH-1:0]       bin,
    input  wire [OUT_WIDTH-1:0]   y_opt,
    input  wire [OUT_WIDTH-1:0]   y_unopt,
    input  wire                   done_opt,
    input  wire                   done_unopt,

    output reg                    load_new,
    output reg                    start_opt,
    output reg                    start_unopt,
    output reg [2:0]              state,

    output reg [31:0]             test_vector,
    output reg [31:0]             wait_cycles,
    output reg [31:0]             errors,
    output reg [31:0]             total_cycles,
    
    output reg                    got_opt,
    output reg                    got_unopt,
    output reg [OUT_WIDTH-1:0]    y_opt_latched,
    output reg [OUT_WIDTH-1:0]    y_unopt_latched,

    output reg                    done
);

    localparam S_IDLE     = 3'd0;
    localparam S_LOAD     = 3'd1;
    localparam S_WAIT     = 3'd2;
    localparam S_EVAL     = 3'd3;
    localparam S_DONE_ALL = 3'd4;

    reg [2:0] next_state;

    always @* begin
        next_state = state;
        case (state)
            S_IDLE: begin
                if (rst_n && test_vector < TOTAL_VECTORS)
                    next_state = S_LOAD;
                else if (rst_n && test_vector >= TOTAL_VECTORS)
                    next_state = S_DONE_ALL;
            end

            S_LOAD: begin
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
            load_new     <= 1'b0;
            done         <= 1'b0;
        end else begin
            state        <= next_state;
            total_cycles <= total_cycles + 1;
            load_new     <= 1'b0;
            done         <= 1'b0;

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
                    start_opt    <= 1'b1;
                    start_unopt  <= 1'b1;
                end

                S_WAIT: begin
                    wait_cycles <= wait_cycles + 1;

                    if (done_opt && !got_opt) begin
                        got_opt       <= 1'b1;
                        y_opt_latched <= y_opt;
                        start_opt     <= 1'b0;
                    end

                    if (done_unopt && !got_unopt) begin
                        got_unopt       <= 1'b1;
                        y_unopt_latched <= y_unopt;
                        start_unopt     <= 1'b0;
                    end

                    if (wait_cycles >= MAX_WAIT_CYCLES) begin
                        start_opt   <= 1'b0;
                        start_unopt <= 1'b0;
                    end
                end

                S_EVAL: begin
                    if (got_opt && got_unopt) begin
                        if (y_opt_latched !== y_unopt_latched) begin
                            errors <= errors + 1;
                        end
                    end else begin
                        errors <= errors + 1;
                    end

                    test_vector <= test_vector + 1;
                    got_opt     <= 1'b0;
                    got_unopt   <= 1'b0;
                    wait_cycles <= 0;
                    
                    if (test_vector >= TOTAL_VECTORS - 1) begin
                        done <= 1'b1;
                    end
                end

                S_DONE_ALL: begin
                    done <= 1'b1;
                end
            endcase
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
    wire        load_new;
    wire [WIDTH-1:0] ain, bin;
    wire [OUT_WIDTH-1:0] y_opt, y_unopt;
    wire        done_opt, done_unopt;

    wire        start_opt;
    wire        start_unopt;

    wire [2:0]  state;
    integer     test_vector;
    integer     wait_cycles;
    integer     errors;
    integer     total_cycles;
    wire        done;
    wire        got_opt, got_unopt;
    wire [OUT_WIDTH-1:0] y_opt_latched, y_unopt_latched;

    localparam S_IDLE     = 3'd0;
    localparam S_LOAD     = 3'd1;
    localparam S_WAIT     = 3'd2;
    localparam S_EVAL     = 3'd3;
    localparam S_DONE_ALL = 3'd4;
    
    reg [2:0]   prev_state;
    reg         prev_done_opt, prev_done_unopt;
    reg [31:0]  prev_wait_cycles;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst_n, load_new,
                     start_opt, start_unopt,
                     ain, bin,
                     y_opt, y_unopt, done_opt, done_unopt,
                     state, test_vector, wait_cycles, errors, total_cycles, done);
    end

    initial begin
        rst_n = 0;
        repeat (3) @(posedge clk);
        rst_n = 1;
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

    stimulus_control_fsm #(
        .WIDTH(WIDTH),
        .OUT_WIDTH(OUT_WIDTH),
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES),
        .TOTAL_VECTORS(TOTAL_VECTORS)
    ) fsm (
        .clk(clk),
        .rst_n(rst_n),
        .ain(ain),
        .bin(bin),
        .y_opt(y_opt),
        .y_unopt(y_unopt),
        .done_opt(done_opt),
        .done_unopt(done_unopt),
        .load_new(load_new),
        .start_opt(start_opt),
        .start_unopt(start_unopt),
        .state(state),
        .test_vector(test_vector),
        .wait_cycles(wait_cycles),
        .errors(errors),
        .total_cycles(total_cycles),
        .got_opt(got_opt),
        .got_unopt(got_unopt),
        .y_opt_latched(y_opt_latched),
        .y_unopt_latched(y_unopt_latched),
        .done(done)
    );

    always @(posedge clk) begin
        if (!rst_n) begin
            prev_state       <= S_IDLE;
            prev_done_opt    <= 1'b0;
            prev_done_unopt  <= 1'b0;
            prev_wait_cycles <= 0;
        end else begin
            prev_state       <= state;
            prev_done_opt    <= done_opt;
            prev_done_unopt  <= done_unopt;
            prev_wait_cycles <= wait_cycles;

            if (state == S_LOAD && prev_state != S_LOAD) begin
                $display("Time=%0t | Vector %0d | Loading new operands",
                         $time, test_vector+1);
            end

            if (state == S_WAIT) begin
                if (done_opt && !prev_done_opt) begin
                    $display("Time=%0t | Vector %0d | OPT  done in %0d cycles | y=%08h",
                             $time, test_vector, wait_cycles, y_opt);
                end

                if (done_unopt && !prev_done_unopt) begin
                    $display("Time=%0t | Vector %0d | UNOPT done in %0d cycles | y=%08h",
                             $time, test_vector, wait_cycles, y_unopt);
                end

                if (wait_cycles >= MAX_WAIT_CYCLES && prev_wait_cycles < MAX_WAIT_CYCLES) begin
                    if (!done_opt) begin
                        $display("Time=%0t | Vector %0d | OPT TIMEOUT after %0d cycles",
                                 $time, test_vector, wait_cycles);
                    end
                    if (!done_unopt) begin
                        $display("Time=%0t | Vector %0d | UNOPT TIMEOUT after %0d cycles",
                                 $time, test_vector, wait_cycles);
                    end
                end
            end

            // Detect evaluation results
            if (state == S_EVAL && prev_state == S_WAIT) begin
                if (got_opt && got_unopt) begin
                    if (y_opt_latched === y_unopt_latched) begin
                        $display("Time=%0t | Vector %0d | MATCH | y=%08h",
                                 $time, test_vector, y_opt_latched);
                    end else begin
                        $display("Time=%0t | Vector %0d | MISMATCH | opt=%08h unopt=%08h",
                                 $time, test_vector, y_opt_latched, y_unopt_latched);
                    end
                end else begin
                    $display("Time=%0t | Vector %0d | TIMEOUT -> counted as failure",
                             $time, test_vector);
                end
            end
        end
    end

    always @(posedge clk) begin
        if (!rst_n) begin
        end else if (done) begin
            $display("Simulation completed.");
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

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule