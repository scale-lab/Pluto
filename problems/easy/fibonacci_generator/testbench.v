// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module scoreboard #(
    parameter int TOTAL_RESULTS = 200,
    parameter int MAX_CYCLES    = 200000,
    parameter int WIDTH         = 32
)(
    input  logic             clk,
    input  logic             resetn,

    input  logic [WIDTH-1:0] dout_opt,
    input  logic [WIDTH-1:0] dout_unopt,
    input  logic             valid_opt,
    input  logic             valid_unopt,

    output logic [31:0]      errors
);

    int cycles;
    int compared;
    int opt_seen, unopt_seen;

    logic [WIDTH-1:0] opt_q[$];
    logic [WIDTH-1:0] unopt_q[$];

    logic [WIDTH-1:0] last_opt_pushed, last_unopt_pushed;
    logic             opt_has_last,    unopt_has_last;

    always @(posedge clk) begin
        if (!resetn) begin
            cycles        <= 0;
            compared      <= 0;
            errors        <= 0;
            opt_seen      <= 0;
            unopt_seen    <= 0;
            opt_has_last  <= 1'b0;
            unopt_has_last<= 1'b0;
            last_opt_pushed   <= '0;
            last_unopt_pushed <= '0;
            opt_q.delete();
            unopt_q.delete();
        end else begin
            cycles <= cycles + 1;

            if (valid_opt) begin
                if (!opt_has_last || (dout_opt !== last_opt_pushed)) begin
                    opt_q.push_back(dout_opt);
                    last_opt_pushed <= dout_opt;
                    opt_has_last <= 1'b1;
                    opt_seen <= opt_seen + 1;
                end
            end

            if (valid_unopt) begin
                if (!unopt_has_last || (dout_unopt !== last_unopt_pushed)) begin
                    unopt_q.push_back(dout_unopt);
                    last_unopt_pushed <= dout_unopt;
                    unopt_has_last <= 1'b1;
                    unopt_seen <= unopt_seen + 1;
                end
            end

            if ((compared < TOTAL_RESULTS) && (opt_q.size() > 0) && (unopt_q.size() > 0)) begin
                logic [WIDTH-1:0] o, u;
                o = opt_q.pop_front();
                u = unopt_q.pop_front();

                if (o !== u) begin
                    errors <= errors + 1;
                    $display("Time=%0t | Result %0d | opt=%h | unopt=%h | MISMATCH",
                             $time, compared+1, o, u);
                end else begin
                    $display("Time=%0t | Result %0d | opt=%h | unopt=%h | MATCH",
                             $time, compared+1, o, u);
                end

                compared <= compared + 1;
            end

            if (compared >= TOTAL_RESULTS) begin
                $display("DONE at Time=%0t | errors=%0d / results=%0d | cycles=%0d | opt_seen=%0d unopt_seen=%0d | opt_q=%0d unopt_q=%0d",
                         $time, errors, compared, cycles, opt_seen, unopt_seen, opt_q.size(), unopt_q.size());
                $finish;
            end

            if (cycles >= MAX_CYCLES) begin
                $display("TIMEOUT at Time=%0t | compared=%0d | errors=%0d | opt_seen=%0d unopt_seen=%0d | opt_q=%0d unopt_q=%0d",
                         $time, compared, errors, opt_seen, unopt_seen, opt_q.size(), unopt_q.size());
                errors <= errors + 1;
                $finish;
            end
        end
    end

endmodule



module tb;

    logic clk = 1'b0;
    always #5 clk = ~clk;

    logic resetn = 1'b0;
    initial begin
        #10  resetn = 1'b1;
      #200 resetn = 1'b0;
        #10  resetn = 1'b1;
    end

    localparam int TOTAL_RESULTS = 200;
    localparam int MAX_CYCLES    = 200000;

    logic [31:0] dout_opt, dout_unopt;
    logic        valid_opt, valid_unopt;
    logic [31:0] errors;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);
    end

    opt_model opt_u (
        .clk   (clk),
        .resetn(resetn),
        .out   (dout_opt),
        .valid (valid_opt)
    );

    unopt_model unopt_u (
        .clk   (clk),
        .resetn(resetn),
        .out   (dout_unopt),
        .valid (valid_unopt)
    );

    scoreboard #(
        .TOTAL_RESULTS(TOTAL_RESULTS),
        .MAX_CYCLES   (MAX_CYCLES),
        .WIDTH        (32)
    ) sb (
        .clk        (clk),
        .resetn     (resetn),
        .dout_opt   (dout_opt),
        .dout_unopt (dout_unopt),
        .valid_opt  (valid_opt),
        .valid_unopt(valid_unopt),
        .errors     (errors)
    );

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_RESULTS);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
