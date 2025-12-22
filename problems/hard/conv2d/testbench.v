// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input  wire        clk,
    input  wire        rstn,
    input  wire        load_new, 
    output reg [71:0]  image,
    output reg [31:0]  kernel
);
    integer i;
    initial begin
        image  = 0;
        kernel = 0;
    end

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            image <= 0;
            kernel <= 0;
        end else if (load_new) begin
            for (i = 0; i < 9; i = i + 1)
                image[i*8 +: 8] <= $random;
            for (i = 0; i < 4; i = i + 1)
                kernel[i*8 +: 8] <= $random;
        end
    end
endmodule

module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk; 

    reg  rstn = 0;
    initial begin
        #20 rstn = 1; 
    end

    parameter MAX_WAIT_CYCLES = 50; 
    parameter TOTAL_VECTORS = 200;  

    reg  in_valid = 0;
    wire out_valid_opt;
    wire out_valid_unopt;
    reg  load_new = 0;

    wire [71:0] image;
    wire [31:0] kernel;

    wire [63:0] result_opt;
    wire [63:0] result_unopt;

    integer errors = 0;
    integer test_vector = 0;
    integer wait_cycles = 0;
    integer total_cycles = 0;

    localparam IDLE = 2'b00;
    localparam LOAD_VECTOR = 2'b01;
    localparam WAIT_MATCH = 2'b10;
    localparam VECTOR_DONE = 2'b11;

    reg [1:0] state = IDLE;
    reg [1:0] next_state;

    stimulus_gen stim1 (
        .clk(clk),
        .rstn(rstn),
        .load_new(load_new),
        .image(image),
        .kernel(kernel)
    );

    opt_model opt_model (
        .clk(clk),
        .rstn(rstn),
        .in_valid(in_valid),
        .image(image),
        .kernel(kernel),
        .out_valid(out_valid_opt),
        .result(result_opt)
    );

    unopt_model unopt_model (
        .clk(clk),
        .rstn(rstn),
        .in_valid(in_valid),
        .image(image),
        .kernel(kernel),
        .out_valid(out_valid_unopt),
        .result(result_unopt)
    );

    wire tb_match = (out_valid_opt && out_valid_unopt && (result_opt === result_unopt)) ||
                    (!out_valid_opt && !out_valid_unopt);

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rstn, in_valid, image, kernel, result_opt, result_unopt, 
                  out_valid_opt, out_valid_unopt, state, test_vector, wait_cycles);
    end

    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (rstn && test_vector < TOTAL_VECTORS) begin
                    next_state = LOAD_VECTOR;
                end
            end
            
            LOAD_VECTOR: begin
                next_state = WAIT_MATCH;
            end
            
            WAIT_MATCH: begin
                if (out_valid_opt && out_valid_unopt && tb_match) begin
                    next_state = VECTOR_DONE;
                end else if (wait_cycles >= MAX_WAIT_CYCLES) begin
                    next_state = VECTOR_DONE;  
                end
            end
            
            VECTOR_DONE: begin
                if (test_vector < TOTAL_VECTORS) begin
                    next_state = LOAD_VECTOR;
                end else begin
                    next_state = IDLE; 
                end
            end
        endcase
    end

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            state <= IDLE;
            test_vector <= 0;
            wait_cycles <= 0;
            errors <= 0;
            load_new <= 0;
            in_valid <= 0;
            total_cycles <= 0;
        end else begin
            state <= next_state;
            total_cycles <= total_cycles + 1;
            
            case (state)
                IDLE: begin
                    wait_cycles <= 0;
                    load_new <= 0;
                    in_valid <= 0;
                end
                
                LOAD_VECTOR: begin
                    load_new <= 1;
                    in_valid <= 1; 
                    wait_cycles <= 0;
                    test_vector <= test_vector + 1;
                    $display("Time=%0t | Loading test vector %0d", $time, test_vector + 1);
                    $display(" image   = %h", image);
                    $display(" kernel  = %h", kernel);
                end
                
                WAIT_MATCH: begin
                    load_new <= 0;
                    in_valid <= 1; 
                    wait_cycles <= wait_cycles + 1;
                    
                    if (wait_cycles % 5 == 0 || out_valid_opt || out_valid_unopt) begin
                        $display("Time=%0t | Vector %0d | Cycle %0d", $time, test_vector, wait_cycles);
                        $display(" opt     = %h (valid=%b)", result_opt, out_valid_opt);
                        $display(" unopt   = %h (valid=%b)", result_unopt, out_valid_unopt);
                        $display(" match   = %b", tb_match);
                        $display("------------------------------");
                    end
                    
                    if (out_valid_opt && out_valid_unopt && tb_match) begin
                        $display("Time=%0t | Vector %0d | MATCH after %0d cycles", $time, test_vector, wait_cycles);
                        $display(" image   = %h", image);
                        $display(" kernel  = %h", kernel);
                        $display(" result  = %h", result_opt);
                    end else if (wait_cycles >= MAX_WAIT_CYCLES) begin
                        $display("Time=%0t | Vector %0d | TIMEOUT after %0d cycles", $time, test_vector, wait_cycles);
                        $display(" opt     = %h (valid=%b)", result_opt, out_valid_opt);
                        $display(" unopt   = %h (valid=%b)", result_unopt, out_valid_unopt);
                        errors <= errors + 1;
                    end
                end
                
                VECTOR_DONE: begin
                    in_valid <= 0; 
                    if (test_vector >= TOTAL_VECTORS) begin
                        $display("=====================================");
                        $display("Simulation completed.");
                        $display("Total test vectors: %0d", TOTAL_VECTORS);
                        $display("Failed vectors (timeouts): %0d", errors);
                        $display("Success rate: %0.1f%%", (TOTAL_VECTORS - errors) * 100.0 / TOTAL_VECTORS);
                        $display("Total simulation cycles: %0d", total_cycles);
                        $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_VECTORS);
                        $display("Simulation finished at %0t ps", $time);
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