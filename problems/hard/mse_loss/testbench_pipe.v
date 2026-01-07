// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps 

module stimulus_gen (
    input  clk,
    output reg signed [3:0] in_0_0, in_0_1, in_0_2, in_0_3, 
    output reg signed [3:0] in_1_0, in_1_1, in_1_2, in_1_3, 
    output reg enable,
    output reg rst_n
);
    initial begin
        in_0_0 = 0; in_0_1 = 0; in_0_2 = 0; in_0_3 = 0;
        in_1_0 = 0; in_1_1 = 0; in_1_2 = 0; in_1_3 = 0;
        enable = 0; rst_n = 0;
        #20 rst_n = 1;  
        #10 enable = 1;
    end

    always @(posedge clk) begin
        if (rst_n && enable) begin
            in_0_0 <= $random % 16;
            in_0_1 <= $random % 16;
            in_0_2 <= $random % 16;
            in_0_3 <= $random % 16;
            in_1_0 <= $random % 16;
            in_1_1 <= $random % 16;
            in_1_2 <= $random % 16;
            in_1_3 <= $random % 16;
            enable <= ($random % 10) != 0;
        end else if (rst_n && !enable) begin
            enable <= ($random % 5) == 0;
        end
    end
endmodule

module tb_mse_loss();
    reg clk = 0;
    always #5 clk = ~clk;

    wire rst_n, enable;
    wire signed [3:0] in_0_0, in_0_1, in_0_2, in_0_3;
    wire signed [3:0] in_1_0, in_1_1, in_1_2, in_1_3;
    wire signed [31:0] dout_opt, dout_unopt;

    reg signed [31:0] dout_unopt_delayed [0:4];
    integer idx;
    initial for (idx = 0; idx < 5; idx = idx + 1)
        dout_unopt_delayed[idx] = 0;

    always @(posedge clk) begin
        dout_unopt_delayed[4] <= dout_unopt_delayed[3];
        dout_unopt_delayed[3] <= dout_unopt_delayed[2];
        dout_unopt_delayed[2] <= dout_unopt_delayed[1];
        dout_unopt_delayed[1] <= dout_unopt_delayed[0];
        dout_unopt_delayed[0] <= dout_unopt;
    end

    stimulus_gen stim (
        .clk(clk),
        .in_0_0(in_0_0), .in_0_1(in_0_1), .in_0_2(in_0_2), .in_0_3(in_0_3),
        .in_1_0(in_1_0), .in_1_1(in_1_1), .in_1_2(in_1_2), .in_1_3(in_1_3),
        .enable(enable),
        .rst_n(rst_n)
    );

    opt_model    u_opt   (.clk(clk), .rst_n(rst_n), .enable(enable),
                          .in_0_0(in_0_0), .in_0_1(in_0_1), .in_0_2(in_0_2), .in_0_3(in_0_3),
                          .in_1_0(in_1_0), .in_1_1(in_1_1), .in_1_2(in_1_2), .in_1_3(in_1_3),
                          .out(dout_opt));

    unopt_model  u_unopt (.clk(clk), .rst_n(rst_n), .enable(enable),
                          .in_0_0(in_0_0), .in_0_1(in_0_1), .in_0_2(in_0_2), .in_0_3(in_0_3),
                          .in_1_0(in_1_0), .in_1_1(in_1_1), .in_1_2(in_1_2), .in_1_3(in_1_3),
                          .out(dout_unopt));

    integer errors = 0, clocks = 0;
    integer total_cycles = 200;

    initial begin
        $dumpfile("mse_loss_wave.vcd");
        $dumpvars(1, clk, rst_n, enable,
                  in_0_0, in_0_1, in_0_2, in_0_3,
                  in_1_0, in_1_1, in_1_2, in_1_3,
                  dout_opt, dout_unopt_delayed[4]);
    end

    always @(posedge clk) begin
        clocks = clocks + 1;
        #1;  

        if (enable) begin
            if (dout_opt !== dout_unopt_delayed[4]) begin
                errors = errors + 1;
                $display("Time=%0t | Cycle=%0d | rst_n=%b | enable=%b | din=[%d,%d,%d,%d,%d,%d,%d,%d] | opt_out=%d | unopt_out=%d | match=%b",
                 $time, clocks, rst_n, enable,
                 in_0_0, in_0_1, in_0_2, in_0_3, in_1_0, in_1_1, in_1_2, in_1_3,
                 dout_opt, dout_unopt_delayed[4]);
            end
        end

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %0d out of %0d enabled samples", errors, total_cycles);
            $finish;
        end
    end

    initial begin
        #1000000;
        $display("TIMEOUT");
        $finish;
    end
endmodule
