// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen #(
    parameter int WIDTH = 8
)(
    input  logic             clk,
    input  logic             rst_n,
    input  logic             ready,          
    output logic [WIDTH-1:0]  payload,
    output logic             payload_valid   
);
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            payload       <= '0;
            payload_valid <= 1'b0;
        end else begin
            payload_valid <= 1'b0;
            if (ready) begin
                payload       <= $random;
                payload_valid <= 1'b1;
            end
        end
    end
endmodule



module serializer #(
    parameter int WIDTH = 8
)(
    input  logic             clk,
    input  logic             rst_n,
    input  logic [WIDTH-1:0] payload,
    input  logic             payload_valid,

    output logic             ready,
    output logic             din_serial,
    output logic             din_valid
);
    logic [WIDTH-1:0] shreg;
    int unsigned idx;
    logic busy;

    assign ready = rst_n && !busy;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            shreg      <= '0;
            idx        <= 0;
            busy       <= 1'b0;
            din_serial <= 1'b0;
            din_valid  <= 1'b0;
        end else begin
            if (!busy && payload_valid) begin
                shreg <= payload;
                idx   <= 0;
                busy  <= 1'b1;
            end

            if (busy) begin
                din_serial <= shreg[idx];
                din_valid  <= 1'b1;

                if (idx == WIDTH-1) begin
                    busy <= 1'b0;
                    idx  <= 0;
                end else begin
                    idx <= idx + 1;
                end
            end else begin
                din_valid <= 1'b0;
            end
        end
    end
endmodule


module scoreboard #(
    parameter int TOTAL_RESULTS = 200,
    parameter int MAX_CYCLES    = 200000,
    parameter int WIDTH         = 8
)(
    input  logic             clk,
    input  logic             rst_n,

    input  logic [WIDTH-1:0] dout_opt,
    input  logic [WIDTH-1:0] dout_unopt,
    input  logic             vld_opt,
    input  logic             vld_unopt,

    output logic [31:0]      errors
);
    int cycles;
    int compared;
    int opt_seen, unopt_seen;

    logic vld_opt_d, vld_unopt_d;

    logic [WIDTH-1:0] opt_q[$];
    logic [WIDTH-1:0] unopt_q[$];

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            vld_opt_d   <= 1'b0;
            vld_unopt_d <= 1'b0;
        end else begin
            vld_opt_d   <= vld_opt;
            vld_unopt_d <= vld_unopt;
        end
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            cycles     <= 0;
            compared   <= 0;
            errors     <= 0;
            opt_seen   <= 0;
            unopt_seen <= 0;
            opt_q.delete();
            unopt_q.delete();
        end else begin
            cycles <= cycles + 1;

            if (vld_opt && !vld_opt_d) begin
                opt_q.push_back(dout_opt);
                opt_seen <= opt_seen + 1;
            end
            if (vld_unopt && !vld_unopt_d) begin
                unopt_q.push_back(dout_unopt);
                unopt_seen <= unopt_seen + 1;
            end

            if ((compared < TOTAL_RESULTS) && (opt_q.size() > 0) && (unopt_q.size() > 0)) begin
                logic [WIDTH-1:0] o, u;
                o = opt_q.pop_front();
                u = unopt_q.pop_front();

                if (o !== u) begin
                    errors <= errors + 1;
                    $display("Time=%0t | Result %0d | opt=0x%0h | unopt=0x%0h | MISMATCH",
                             $time, compared+1, o, u);
                end else begin
                    $display("Time=%0t | Result %0d | opt=0x%0h | unopt=0x%0h | MATCH",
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
                $finish;
            end
        end
    end
endmodule



module tb;

    localparam int IN_WIDTH      = 8;
    localparam int OUT_WIDTH     = 8;      
    localparam int TOTAL_RESULTS = 200;
    localparam int MAX_CYCLES    = 200000;

    logic clk = 1'b0;
    always #5 clk = ~clk;

    logic rst_n;
    initial begin
        rst_n = 1'b0;
        #30 rst_n = 1'b1;
        #200 rst_n = 1'b0;
        #200 rst_n = 1'b1;
    end

    logic [IN_WIDTH-1:0] payload;
    logic payload_valid;
    logic ready;

    logic din_serial, din_valid;

    logic [OUT_WIDTH-1:0] out_opt, out_unopt;
    logic                 vld_opt, vld_unopt;

    logic [31:0] errors;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);
    end

    stimulus_gen #(
        .WIDTH(IN_WIDTH)
    ) stim (
        .clk          (clk),
        .rst_n        (rst_n),
        .ready        (ready),
        .payload      (payload),
        .payload_valid(payload_valid)
    );

    serializer #(
        .WIDTH(IN_WIDTH)
    ) ser (
        .clk         (clk),
        .rst_n       (rst_n),
        .payload     (payload),
        .payload_valid(payload_valid),
        .ready       (ready),
        .din_serial  (din_serial),
        .din_valid   (din_valid)
    );

    opt_model opt (
        .clk           (clk),
        .rst_n         (rst_n),
        .din_serial    (din_serial),
        .din_valid     (din_valid),
        .dout_parallel (out_opt),
        .dout_valid    (vld_opt)
    );

    unopt_model unopt (
        .clk           (clk),
        .rst_n         (rst_n),
        .din_serial    (din_serial),
        .din_valid     (din_valid),
        .dout_parallel (out_unopt),
        .dout_valid    (vld_unopt)
    );

    scoreboard #(
        .TOTAL_RESULTS(TOTAL_RESULTS),
        .MAX_CYCLES   (MAX_CYCLES),
        .WIDTH        (OUT_WIDTH)
    ) sb (
        .clk       (clk),
        .rst_n     (rst_n),
        .dout_opt  (out_opt),
        .dout_unopt(out_unopt),
        .vld_opt   (vld_opt),
        .vld_unopt (vld_unopt),
        .errors    (errors)
    );

    initial begin
        #10000000;
        $display("TIMEOUT");
        $finish;
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_RESULTS);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
