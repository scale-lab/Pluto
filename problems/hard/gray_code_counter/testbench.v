// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input  clk,
    input  start_new,
    output reg resetn
);

    initial begin
        resetn = 0;
    end

    always @(posedge clk) begin
        if (start_new) begin
            resetn <= 1'b0;
            @(posedge clk);
            @(posedge clk);
            resetn <= 1'b1;
        end
    end
endmodule


module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk;

    reg rst = 1;
    initial begin
        #12 rst = 0;
    end

    parameter DATA_WIDTH   = 8;
    parameter TOTAL_CYCLES = 200;

    wire resetn;
    wire [DATA_WIDTH-1:0] out_opt, out_unopt;

    reg start_new = 0;

    integer errors    = 0;
    integer errortime = 0;
    integer clocks    = 0;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst, start_new, resetn, out_opt, out_unopt);
    end

    wire tb_match;
    assign tb_match = (out_opt === out_unopt);

    stimulus_gen stim (
        .clk(clk),
        .start_new(start_new),
        .resetn(resetn)
    );

    opt_model #(.DATA_WIDTH(DATA_WIDTH)) opt (
        .clk(clk),
        .resetn(resetn),
        .out(out_opt)
    );

    unopt_model #(.DATA_WIDTH(DATA_WIDTH)) unopt (
        .clk(clk),
        .resetn(resetn),
        .out(out_unopt)
    );

    initial begin
        start_new = 0;
        wait(!rst);
        @(posedge clk);
        start_new <= 1'b1;
        @(posedge clk);
        start_new <= 1'b0;
    end

    always @(posedge clk) begin
        if (rst) begin
            clocks    <= 0;
            errors    <= 0;
            errortime <= 0;
        end else begin
            clocks <= clocks + 1;

            if (!tb_match) begin
                if (errors == 0) errortime <= $time;
                errors <= errors + 1;
            end

            $display("Time=%0t | Cycle=%0d | rst=%b resetn=%b | opt=%h unopt=%h | match=%b",
                     $time, clocks, rst, resetn, out_opt, out_unopt, tb_match);

            if (clocks >= TOTAL_CYCLES) begin
                $finish;
            end
        end
    end

    initial begin
        #1000000
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
