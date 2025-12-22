// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input clk,
    input rst,
    output reg enable,
    output reg signed [15:0] gradient,
    output reg [7:0] learning_rate,
    output reg signed [15:0] current_weight
);
    initial begin
        enable = 0;
        gradient = 0;
        learning_rate = 0;
        current_weight = 0;
    end

    always @(posedge clk) begin
        if (rst) begin
            enable <= 0;
            gradient <= 0;
            learning_rate <= 0;
            current_weight <= 0;
        end else begin
            enable <= $random % 2;
            gradient <= $random;
            learning_rate <= $random % 256;
            current_weight <= $random;
        end
    end
endmodule

module tb();

    reg clk = 0;
    reg rst = 1;
    initial forever #5 clk = ~clk; 

    wire enable;
    wire signed [15:0] gradient;
    wire [7:0] learning_rate;
    wire signed [15:0] current_weight;
    wire signed [15:0] updated_weight_opt;
    wire signed [15:0] updated_weight_ref; 

    reg [2:0]             enable_pipe;
    reg signed [15:0]     gradient_pipe [0:2];
    reg [7:0]             lr_pipe [0:2];
    reg signed [15:0]     weight_pipe [0:2];

    integer clocks = 0;
    integer errors = 0;
    integer total_cycles = 200;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst, enable, gradient, learning_rate, current_weight,
                  updated_weight_opt, updated_weight_ref);
    end

    stimulus_gen stim (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .gradient(gradient),
        .learning_rate(learning_rate),
        .current_weight(current_weight)
    );

    opt_model #(
        .DATA_WIDTH(16),
        .LR_WIDTH(8),
        .FRAC_BITS(8)
    ) opt_model_inst (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .gradient(gradient),
        .learning_rate(learning_rate),
        .current_weight(current_weight),
        .updated_weight(updated_weight_opt)
    );

    unopt_model #(
        .DATA_WIDTH(16),
        .LR_WIDTH(8),
        .FRAC_BITS(8)
    ) unopt_model_inst (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .gradient(gradient),
        .learning_rate(learning_rate),
        .current_weight(current_weight),
        .updated_weight(updated_weight_ref)
    );

    integer i;
    initial begin
        for (i = 0; i < 3; i = i + 1) begin
            gradient_pipe[i] = 0;
            lr_pipe[i] = 0;
            weight_pipe[i] = 0;
        end
        enable_pipe = 0;
        
        #20 rst = 0;
    end

    always @(posedge clk) begin
        if (!rst) begin
            for (i = 0; i < 3; i = i + 1) begin
                gradient_pipe[i] <= 0;
                lr_pipe[i] <= 0;
                weight_pipe[i] <= 0;
            end
            enable_pipe <= 3'b000;
        end else begin
            gradient_pipe[2] <= gradient_pipe[1];
            gradient_pipe[1] <= gradient_pipe[0];
            gradient_pipe[0] <= gradient;

            lr_pipe[2] <= lr_pipe[1];
            lr_pipe[1] <= lr_pipe[0];
            lr_pipe[0] <= learning_rate;

            weight_pipe[2] <= weight_pipe[1];
            weight_pipe[1] <= weight_pipe[0];
            weight_pipe[0] <= current_weight;

            enable_pipe[2] <= enable_pipe[1];
            enable_pipe[1] <= enable_pipe[0];
            enable_pipe[0] <= enable;
        end
    end

    always @(posedge clk) begin
        if (!rst) begin
            clocks = clocks + 1;

            if (enable_pipe[2]) begin 
                integer mult;
                integer scaled;
                integer expected;

                mult = gradient_pipe[2] * lr_pipe[2];
                scaled = mult >>> 8; 
                expected = weight_pipe[2] - scaled;

                if (updated_weight_opt !== expected) begin
                    $display("❌ MISMATCH at cycle %0d | opt=%d | exp=%d",
                        clocks, updated_weight_opt, expected);
                    errors = errors + 1;
                end
            end

            if (clocks >= total_cycles) begin
                $display("----------------------------------------");
                $display("✅ Simulation completed.");
                $display("🔍 Total mismatches: %0d out of %0d enabled cycles", errors, clocks);
                $display("----------------------------------------");
                $finish;
            end
        end
    end

    initial begin
        #1000000
        $display("⏰ TIMEOUT");
        $finish;
    end

endmodule