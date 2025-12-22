// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ns / 1 ps

module tb_opt_model;

    reg clk = 0;
    reg rst = 1;
    always #5 clk = ~clk;  

    reg [7:0] x;
    wire [15:0] y;

    localparam LATENCY = 7;
    localparam TOTAL_CYCLES = 100;

    localparam signed [7:0] h0 = 8'd2,
                            h1 = 8'd3,
                            h2 = 8'd1,
                            h3 = 8'd4;

    opt_model dut (
        .clk(clk),
        .rst(rst),
        .x(x),
        .y(y)
    );

    reg [7:0] x_hist [0:20]; 
    reg [15:0] golden_y;

    integer i, cycle = 0, errors = 0;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_opt_model);

        for (i = 0; i < 21; i = i + 1)
            x_hist[i] = 0;

        x = 0;
        rst = 1;
        #20 rst = 0;

        repeat (TOTAL_CYCLES) begin
            @(posedge clk);

            x <= $random;

            for (i = 20; i > 0; i = i - 1)
                x_hist[i] <= x_hist[i-1];
            x_hist[0] <= x;

            golden_y = $signed(h0) * $signed(x_hist[3]) +
                       $signed(h1) * $signed(x_hist[4]) +
                       $signed(h2) * $signed(x_hist[5]) +
                       $signed(h3) * $signed(x_hist[6]);

            if (cycle >= LATENCY) begin
                if (y !== golden_y) begin
                    $display("❌ MISMATCH at cycle %0d: got y = %d, expected = %d",
                             cycle, y, golden_y);
                    errors = errors + 1;
                end else begin
                    $display("✅ MATCH    at cycle %0d: y = %d", cycle, y);
                end
            end

            cycle = cycle + 1;
        end

        if (errors == 0)
            $display("🎉 Test Passed! All outputs match.");
        else
            $display("❗ Test Failed. Total errors = %0d", errors);

        $finish;
    end
endmodule
