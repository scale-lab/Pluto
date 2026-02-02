// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.

`timescale 1 ps/1 ps

module stimulus_gen #(
    parameter int LANES = 8,
    parameter int W     = 16
)(
    input  logic                    clk,
    input  logic                    resetn,
    output logic                    in_valid,
    output logic signed [LANES*W-1:0] x_flat
);
    int i;
    logic signed [W-1:0] tmp;

    initial begin
        in_valid = 1'b0;
        x_flat   = '0;
    end

    always_ff @(posedge clk) begin
        if (!resetn) begin
            in_valid <= 1'b0;
            x_flat   <= '0;
        end else begin
            in_valid <= 1'b1;

            for (i = 0; i < LANES; i++) begin
                tmp = $signed($random);
                x_flat[i*W +: W] <= tmp;
            end
        end
    end
endmodule


module scoreboard #(
    parameter int TOTAL_RESULTS = 200,
    parameter int MAX_CYCLES    = 200000,
    parameter int WIDTH         = 32,
    parameter int QDEPTH        = 4096
)(
    input  logic                  clk,
    input  logic                  resetn,

    input  logic signed [WIDTH-1:0] dout_opt,
    input  logic signed [WIDTH-1:0] dout_ref,
    input  logic                  run_opt,    
    input  logic                  run_ref,   

    output logic [31:0]           errors
);
    int cycles;
    int compared;
    int opt_seen, ref_seen;

    logic started;

    logic signed [WIDTH-1:0] opt_q[$];
    logic signed [WIDTH-1:0] ref_q[$];

    always_ff @(posedge clk) begin
        if (!resetn) started <= 1'b0;
        else         started <= 1'b1;
    end

    always @(posedge clk) begin
        if (!resetn) begin
            cycles   <= 0;
            compared <= 0;
            errors   <= 0;
            opt_seen <= 0;
            ref_seen <= 0;
            opt_q.delete();
            ref_q.delete();
        end else begin
            cycles <= cycles + 1;

            if (started && run_opt) begin
                if (opt_q.size() < QDEPTH) begin
                    opt_q.push_back(dout_opt);
                    opt_seen <= opt_seen + 1;
                end else begin
                    $display("T=%0t | ERROR: opt queue overflow", $time);
                    $finish;
                end
            end

            if (started && run_ref) begin
                if (ref_q.size() < QDEPTH) begin
                    ref_q.push_back(dout_ref);
                    ref_seen <= ref_seen + 1;
                end else begin
                    $display("T=%0t | ERROR: ref queue overflow", $time);
                    $finish;
                end
            end

            if ((compared < TOTAL_RESULTS) && (opt_q.size() > 0) && (ref_q.size() > 0)) begin
                logic signed [WIDTH-1:0] o, r;
                o = opt_q.pop_front();
                r = ref_q.pop_front();

                if (o !== r) begin
                    errors <= errors + 1;
                    $display("T=%0t | Result %0d | opt=%0d | ref=%0d | MISMATCH",
                             $time, compared+1, o, r);
                end else begin
                    $display("T=%0t | Result %0d | opt=%0d | ref=%0d | MATCH",
                             $time, compared+1, o, r);
                end

                compared <= compared + 1;
            end

            if (compared >= TOTAL_RESULTS) begin
                $display("DONE T=%0t | errors=%0d / results=%0d | cycles=%0d | opt_seen=%0d ref_seen=%0d | optQ=%0d refQ=%0d",
                         $time, errors, compared, cycles, opt_seen, ref_seen, opt_q.size(), ref_q.size());
                $finish;
            end

            if (cycles >= MAX_CYCLES) begin
                $display("TIMEOUT T=%0t | compared=%0d opt_seen=%0d ref_seen=%0d optQ=%0d refQ=%0d",
                         $time, compared, opt_seen, ref_seen, opt_q.size(), ref_q.size());
                errors <= errors + 1;
                $finish;
            end
        end
    end
endmodule


module tb;
    logic clk = 1'b0;
    always #5 clk = ~clk;

    logic resetn;
    initial begin
        resetn = 1'b0;
        #30 resetn = 1'b1;
        #200 resetn = 1'b0;
        #50  resetn = 1'b1;
    end

    localparam int LANES = 8;
    localparam int W     = 16;

    localparam int TOTAL_RESULTS = 200;
    localparam int MAX_CYCLES    = 200000;

    logic                    in_valid;
    logic signed [LANES*W-1:0] x_flat;

    logic                    opt_out_valid, ref_out_valid;
    logic signed [31:0]      opt_y, ref_y;

    logic [31:0] errors;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);
    end

    stimulus_gen #(
        .LANES(LANES),
        .W(W)
    ) stim (
        .clk    (clk),
        .resetn (resetn),
        .in_valid(in_valid),
        .x_flat (x_flat)
    );

    opt_model dut_opt (
        .clk      (clk),
        .rst_n    (resetn),
        .in_valid (in_valid),
        .x_flat   (x_flat),
        .out_valid(opt_out_valid),
        .y        (opt_y)
    );

    unopt_model dut_ref (
        .clk      (clk),
        .rst_n    (resetn),
        .in_valid (in_valid),
        .x_flat   (x_flat),
        .out_valid(ref_out_valid),
        .y        (ref_y)
    );

    scoreboard #(
        .TOTAL_RESULTS(TOTAL_RESULTS),
        .MAX_CYCLES   (MAX_CYCLES),
        .WIDTH        (32)
    ) sb (
        .clk      (clk),
        .resetn   (resetn),
        .dout_opt (opt_y),
        .dout_ref (ref_y),
        .run_opt  (opt_out_valid),
        .run_ref  (ref_out_valid),
        .errors   (errors)
    );

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_RESULTS);
        $display("Simulation finished at %0d ps", $time);
    end
endmodule
