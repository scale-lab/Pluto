// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen #(
    parameter int DATA_WIDTH = 4
)(
    input  wire                               clk,
    input  wire                               rst_n,
    input  wire                               load_new,    
    output reg                                enable,  
    output reg  signed [16*DATA_WIDTH-1:0]    matrix_flat, 
    output reg  signed [ 4*DATA_WIDTH-1:0]    vector_flat 
);
    function automatic signed [DATA_WIDTH-1:0] rand_elem;
        rand_elem = $random;
    endfunction

    integer i;

    initial begin
        enable      = 1'b0;
        matrix_flat = '0;
        vector_flat = '0;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            enable      <= 1'b0;
            matrix_flat <= '0;
            vector_flat <= '0;
        end else if (load_new) begin
            enable <= $random % 2;

            for (i = 0; i < 16; i = i + 1)
                matrix_flat[i*DATA_WIDTH +: DATA_WIDTH] <= rand_elem();

            for (i = 0; i < 4;  i = i + 1)
                vector_flat[i*DATA_WIDTH +: DATA_WIDTH] <= rand_elem();
        end
    end
endmodule


module stimulus_control_fsm #(
    parameter integer MAX_WAIT_CYCLES = 100,
    parameter integer TOTAL_VECTORS   = 200
)(
    input  wire                   clk,
    input  wire                   rst_n,
    input  wire                   tb_match,

    output reg                    load_new,
    output reg [1:0]              state,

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
                if (rst_n && test_vector < TOTAL_VECTORS)
                    next_state = LOAD_VECTOR;
            end

            LOAD_VECTOR: begin
                next_state = WAIT_MATCH;
            end

            WAIT_MATCH: begin
                if (tb_match || wait_cycles >= MAX_WAIT_CYCLES)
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

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state        <= IDLE;
            test_vector  <= 0;
            wait_cycles  <= 0;
            errors       <= 0;
            load_new     <= 0;
            total_cycles <= 0;
            done         <= 0;
        end else begin
            state        <= next_state;
            total_cycles <= total_cycles + 1;
            done         <= 0;

            case (state)
                IDLE: begin
                    load_new    <= 0;
                    wait_cycles <= 0;

                    if (test_vector >= TOTAL_VECTORS) begin
                        done <= 1;
                    end
                end

                LOAD_VECTOR: begin
                    load_new    <= 1;
                    wait_cycles <= 0;
                    test_vector <= test_vector + 1;
                end

                WAIT_MATCH: begin
                    load_new    <= 0;
                    wait_cycles <= wait_cycles + 1;

                    if (!tb_match && wait_cycles >= MAX_WAIT_CYCLES) begin
                        errors <= errors + 1;
                    end
                end

                VECTOR_DONE: begin
                    load_new <= 0;
                end
            endcase
        end
    end

endmodule


module tb;

    localparam int DATA_WIDTH       = 4;
    localparam int MATRIX_W         = 16*DATA_WIDTH;    
    localparam int VECTOR_W         =  4*DATA_WIDTH;  
    localparam int OUT_W_PER_ROW    = 2*DATA_WIDTH;   
    localparam int RESULT_W         =  4*OUT_W_PER_ROW; 

    localparam int MAX_WAIT_CYCLES  = 50;
    localparam int TOTAL_VECTORS    = 200;

    reg clk = 0;
    initial forever #5 clk = ~clk; 

    reg rst_n = 0;
    initial begin
        #20 rst_n = 1; 
    end

    wire                                     enable;
    wire signed [MATRIX_W-1:0]               matrix_flat;
    wire signed [VECTOR_W-1:0]               vector_flat;
    wire signed [RESULT_W-1:0]               out_opt;
    wire signed [RESULT_W-1:0]               out_unopt;

    wire load_new;
    wire [1:0] state;
    integer test_vector;
    integer wait_cycles;
    integer errors;
    integer total_cycles;
    wire done;

    localparam [1:0] IDLE        = 2'b00;
    localparam [1:0] LOAD_VECTOR = 2'b01;
    localparam [1:0] WAIT_MATCH  = 2'b10;
    localparam [1:0] VECTOR_DONE = 2'b11;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);
    end

    wire tb_match;
    assign tb_match = (out_opt === out_unopt);

    stimulus_gen #(.DATA_WIDTH(DATA_WIDTH)) stim (
        .clk         (clk),
        .rst_n       (rst_n),
        .load_new    (load_new),
        .enable      (enable),
        .matrix_flat (matrix_flat),
        .vector_flat (vector_flat)
    );

    wire rst = ~rst_n;

    opt_model #(.DATA_WIDTH(DATA_WIDTH)) dut_opt (
        .clk         (clk),
        .rst         (rst),
        .matrix_flat (matrix_flat),
        .vector_flat (vector_flat),
        .result_flat (out_opt)
    );

    unopt_model #(.DATA_WIDTH(DATA_WIDTH)) dut_ref (
        .clk         (clk),
        .rst         (rst),
        .matrix_flat (matrix_flat),
        .vector_flat (vector_flat),
        .result_flat (out_unopt)
    );

    stimulus_control_fsm #(
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES),
        .TOTAL_VECTORS(TOTAL_VECTORS)
    ) fsm (
        .clk(clk),
        .rst_n(rst_n),
        .tb_match(tb_match),
        .load_new(load_new),
        .state(state),
        .test_vector(test_vector),
        .wait_cycles(wait_cycles),
        .errors(errors),
        .total_cycles(total_cycles),
        .done(done)
    );

    always @(posedge clk) begin
        if (rst_n) begin
            if (state == LOAD_VECTOR) begin
                $display("Time=%0t | Loading vector %0d | enable=%b | M=%0d | V=%0d",
                         $time, test_vector, enable, matrix_flat, vector_flat);
            end

            if (state == WAIT_MATCH && wait_cycles == 0) begin
                $display("Time=%0t | Vector %0d applied | enable=%b | M=%0d | V=%0d",
                         $time, test_vector, enable, matrix_flat, vector_flat);
            end

            if (state == WAIT_MATCH && tb_match) begin
                $display("Time=%0t | Vector %0d | MATCH after %0d cycles | OPT=%0d | REF=%0d",
                         $time, test_vector, wait_cycles, out_opt, out_unopt);
            end

            if (state == WAIT_MATCH && !tb_match && wait_cycles >= MAX_WAIT_CYCLES) begin
                $display("Time=%0t | Vector %0d | TIMEOUT after %0d cycles | OPT=%0d | REF=%0d",
                         $time, test_vector, wait_cycles, out_opt, out_unopt);
            end
        end
    end

    always @(posedge clk) begin
        if (rst_n && done) begin
            $finish;
        end
    end

    initial begin
        #10_000_000;
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_VECTORS);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule