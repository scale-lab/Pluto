// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps / 1 ps

module stimulus_gen (
    input clk,
    input resetn,
    output reg [7:0] in
);
    initial in = 0;

    always @(posedge clk) begin
        if (!resetn)
            in <= 0;
        else 
            in <= $random;
    end
endmodule

module ref_model (
    input signed [7:0] in_0,
    output signed [31:0] out
);
    wire signed [8:0] x_plus_2 = in_0 + 2;
    wire signed [17:0] square  = x_plus_2 * x_plus_2;
    assign out = 3 * square;
endmodule


module tb_opt_model_pipelined();

    reg clk = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;

    wire [7:0] in;
    wire signed [31:0] out_opt, out_ref;

    reg signed [7:0] in_pipeline [0:2];
    integer i;

    integer clocks = 0;
    integer errors = 0;
    integer total_inputs = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, in, out_opt, out_ref);
    end

    stimulus_gen stim (
        .clk(clk),
        .resetn(resetn),
        .in(in)
    );

    unopt_model unopt_model (
        .in_0(in_pipeline[2]),
        .out(out_ref)
    );

    opt_model opt_model (
        .clk(clk),
        .rst(~resetn),
        .in_0(in),
        .out(out_opt)
    );

    initial begin
        resetn = 0;
        for (i = 0; i < 3; i = i + 1)
            in_pipeline[i] = 0;
        #20 resetn = 1;
    end

    always @(posedge clk) begin
        if (!resetn) begin
            for (i = 0; i < 3; i = i + 1)
                in_pipeline[i] <= 0;
        end else begin
            in_pipeline[2] <= in_pipeline[1];
            in_pipeline[1] <= in_pipeline[0];
            in_pipeline[0] <= in;
        end
    end

    always @(posedge clk) begin
        clocks = clocks + 1;

        if (clocks >= 6) begin
            if (out_opt !== out_ref) begin
                $display("MISMATCH at cycle %0d | x = %d | opt_y = %d | ref_y = %d",
                    clocks, in_pipeline[2], out_opt, out_ref);
                errors = errors + 1;
            end else begin
                $display("MATCH at cycle %0d | x = %d | y = %d",
                    clocks, in_pipeline[2], out_opt);
            end
        end

        total_inputs = total_inputs + 1;

        if (total_inputs >= total_cycles) begin
            $display("✅ Simulation completed.");
            $display("🔍 Total mismatches: %1d out of %1d samples", errors, total_inputs);
            $finish;
        end
    end

    initial begin
        #1000000
        $display("⏰ TIMEOUT");
        $finish;
    end

endmodule
