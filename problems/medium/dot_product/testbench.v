// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.

`timescale 1 ps/1 ps

module stimulus_gen (
    input  logic       clk,
    input  logic       resetn,
    output logic [7:0] din
);
    initial din = 8'd0;

    always_ff @(posedge clk) begin
        if (!resetn) din <= 8'd0;
        else         din <= $random;
    end
endmodule


module scoreboard #(
    parameter int TOTAL_RESULTS = 200,
    parameter int MAX_CYCLES    = 200000,
    parameter int WIDTH         = 18
)(
    input  logic             clk,
    input  logic             resetn,

    input  logic [WIDTH-1:0] dout_opt,
    input  logic [WIDTH-1:0] dout_unopt,
    input  logic             run_opt,
    input  logic             run_unopt,
    output reg [31:0]        errors
);

    int cycles;
    int compared;
    int opt_seen, unopt_seen;

    logic run_opt_d, run_unopt_d;
    logic started;

    logic [WIDTH-1:0] opt_q[$];
    logic [WIDTH-1:0] unopt_q[$];

    always_ff @(posedge clk) begin
        if (!resetn) begin
            run_opt_d   <= 1'b0;
            run_unopt_d <= 1'b0;
            started     <= 1'b0;
        end else begin
            run_opt_d   <= run_opt;
            run_unopt_d <= run_unopt;
            started     <= 1'b1;
        end
    end

    always @(posedge clk) begin
        if (!resetn) begin
            cycles     <= 0;
            compared   <= 0;
            errors     <= 0;
            opt_seen   <= 0;
            unopt_seen <= 0;
            opt_q.delete();
            unopt_q.delete();
        end else begin
            cycles <= cycles + 1;

            if (started && run_opt_d) begin
                opt_q.push_back(dout_opt);
                opt_seen <= opt_seen + 1;
            end

            if (started && run_unopt_d) begin
                unopt_q.push_back(dout_unopt);
                unopt_seen <= unopt_seen + 1;
            end

            if ((compared < TOTAL_RESULTS) && (opt_q.size() > 0) && (unopt_q.size() > 0)) begin
                logic [WIDTH-1:0] o, u;
                o = opt_q.pop_front();
                u = unopt_q.pop_front();

                if (o !== u) begin
                    errors <= errors + 1;
                    $display("Time=%0t | Result %0d | opt=%0d | unopt=%0d | MISMATCH",
                             $time, compared+1, o, u);
                end else begin
                    $display("Time=%0t | Result %0d | opt=%0d | unopt=%0d | MATCH",
                             $time, compared+1, o, u);
                end

                compared <= compared + 1;
            end

            if (compared >= TOTAL_RESULTS) begin
                $display("DONE at Time=%0t | errors=%0d / results=%0d | cycles=%0d | opt_seen=%0d unopt_seen=%0d",
                         $time, errors, compared, cycles, opt_seen, unopt_seen);
                $finish;
            end

            if (cycles >= MAX_CYCLES) begin
                $display("TIMEOUT");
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
      #200 resetn = 1'b1;
    end

    localparam int TOTAL_RESULTS = 200;
    localparam int MAX_CYCLES    = 200000;

    logic [7:0]  din;
    logic [17:0] dout_opt, dout_unopt;
    logic        run_opt, run_unopt;
    reg [31:0]   errors; 

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);
    end

    stimulus_gen stim (
        .clk   (clk),
        .resetn(resetn),
        .din   (din)
    );

    opt_model opt_u (
        .din   (din),
        .clk   (clk),
        .resetn(resetn),
        .dout  (dout_opt),
        .run   (run_opt)
    );

    unopt_model unopt_u (
        .din   (din),
        .clk   (clk),
        .resetn(resetn),
        .dout  (dout_unopt),
        .run   (run_unopt)
    );

    scoreboard #(
        .TOTAL_RESULTS(TOTAL_RESULTS),
        .MAX_CYCLES   (MAX_CYCLES),
        .WIDTH        (18)
    ) sb (
        .clk      (clk),
        .resetn   (resetn),
        .dout_opt (dout_opt),
        .dout_unopt(dout_unopt),
        .run_opt  (run_opt),
        .run_unopt(run_unopt),
        .errors   (errors)
    );

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_RESULTS);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
