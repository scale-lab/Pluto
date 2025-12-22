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


module tb;

    localparam int DATA_WIDTH       = 4;
    localparam int MATRIX_W         = 16*DATA_WIDTH;    
    localparam int VECTOR_W         =  4*DATA_WIDTH;  
    localparam int OUT_W_PER_ROW    = 2*DATA_WIDTH;   
    localparam int RESULT_W         =  4*OUT_W_PER_ROW; 

    localparam int LAT_OPT          = 4; 
    localparam int LAT_REF          = 1; 
    localparam int ALIGN            = LAT_OPT - LAT_REF;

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

    reg  load_new = 0;

    integer errors       = 0;
    integer test_vector  = 0;
    integer wait_cycles  = 0;
    integer total_cycles = 0;

    localparam [1:0] IDLE        = 2'b00;
    localparam [1:0] LOAD_VECTOR = 2'b01;
    localparam [1:0] WAIT_MATCH  = 2'b10;
    localparam [1:0] VECTOR_DONE = 2'b11;

    reg [1:0] state = IDLE, next_state;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);
    end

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

    reg signed [RESULT_W-1:0] ref_delay [0:ALIGN-1];
    integer di;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (di=0; di<ALIGN; di=di+1) ref_delay[di] <= '0;
        end else begin
            ref_delay[0] <= out_unopt;
            for (di=1; di<ALIGN; di=di+1) ref_delay[di] <= ref_delay[di-1];
        end
    end

    wire signed [RESULT_W-1:0] ref_aligned = (ALIGN == 0) ? out_unopt : ref_delay[ALIGN-1];

    wire tb_match = (out_opt === ref_aligned);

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

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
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
                    $display("Time=%0t | Loading vector %0d | enable=%b | M=%0d | V=%0d",
                             $time, test_vector + 1, enable, matrix_flat, vector_flat);
                end

                WAIT_MATCH: begin
                    load_new    <= 0;
                    wait_cycles <= wait_cycles + 1;

                    if (tb_match) begin
                        $display("Time=%0t | Vector %0d | MATCH after %0d cycles | OPT=%0d | REF(aligned)=%0d",
                                 $time, test_vector, wait_cycles, out_opt, ref_aligned);
                    end else if (wait_cycles >= MAX_WAIT_CYCLES) begin
                        $display("Time=%0t | Vector %0d | TIMEOUT after %0d cycles | OPT=%0d | REF(aligned)=%0d",
                                 $time, test_vector, wait_cycles, out_opt, ref_aligned);
                        errors <= errors + 1;
                    end
                end

                VECTOR_DONE: begin
                    if (test_vector >= TOTAL_VECTORS) begin
                        $display("=====================================");
                        $display("Simulation completed.");
                        $display("Total vectors     : %0d", TOTAL_VECTORS);
                        $display("Failed (timeouts) : %0d", errors);
                        $display("Success rate      : %0.1f%%",
                                 (TOTAL_VECTORS - errors) * 100.0 / TOTAL_VECTORS);
                        $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_VECTORS);
                        $display("Finished at       : %0t ps", $time);
                        $display("=====================================");
                        $finish;
                    end
                end
            endcase
        end
    end

    initial begin
        #10_000_000;
        $display("GLOBAL TIMEOUT - Simulation took too long");
        $display("Completed %0d / %0d vectors | Failed: %0d", test_vector, TOTAL_VECTORS, errors);
        $finish();
    end

endmodule
