// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns/1ps

module tb_pipelined_accumulator();

    reg clk = 0;
    reg rst = 1;
    always #5 clk = ~clk;

    reg [7:0] x;
    wire [15:0] out;

    opt_model dut (
        .clk(clk),
        .rst(rst),
        .x(x),
        .out(out)
    );

    reg [7:0] x_pipe [0:3];           
    reg [15:0] stage1_sum1 = 0;
    reg [15:0] stage1_sum2 = 0;
    reg [15:0] stage2_sum = 0;
    reg [15:0] stage3_out = 0;     

    integer clocks = 0;
    integer errors = 0;
    integer total_cycles = 100;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_pipelined_accumulator);

        for (int i = 0; i < 4; i = i + 1)
            x_pipe[i] = 0;

        #12 rst = 0;
    end

    always @(posedge clk) begin
        clocks = clocks + 1;

        x <= $random;

        x_pipe[3] <= x_pipe[2];
        x_pipe[2] <= x_pipe[1];
        x_pipe[1] <= x_pipe[0];
        x_pipe[0] <= x;

        stage1_sum1 <= x_pipe[0] + x_pipe[1];
        stage1_sum2 <= x_pipe[2] + x_pipe[3];
        stage2_sum  <= stage1_sum1 + stage1_sum2;
        stage3_out  <= stage2_sum;

        if (clocks >= 7) begin
            $display("Cycle=%0d | x=%h | expected=%h | out=%h | match=%b",
                clocks, x, stage3_out, out, (out === stage3_out));

            if (out !== stage3_out) begin
                errors += 1;
                $display("❌ Mismatch at cycle %0d: expected %h, got %h", clocks, stage3_out, out);
            end
        end else begin
            $display("Cycle=%0d | x=%h | [WARMUP]", clocks, x);
        end

        if (clocks == total_cycles) begin
            $display("\n✅ Simulation finished. Total mismatches: %0d", errors);
            $finish;
        end
    end

endmodule
