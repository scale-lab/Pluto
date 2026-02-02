// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps 

module stimulus_gen (
    input  wire        clk,
    output reg  [7:0]  dividend_rnd,
    output reg  [7:0]  divisor_rnd,
    output reg         sign_rnd,
    output reg         res_ready_rnd
);
    initial begin
        dividend_rnd  = 8'h00;
        divisor_rnd   = 8'h01;
        sign_rnd      = 1'b0;
        res_ready_rnd = 1'b1;
    end

    always @(posedge clk) begin
        dividend_rnd  <= $random;
        divisor_rnd   <= ($random == 0) ? 8'h01 : $random;
        sign_rnd      <= $random;
        res_ready_rnd <= $random;
    end
endmodule


module stimulus_control_fsm #(
    parameter integer TOTAL_OPS = 200,
    parameter integer MAX_WAIT_CYCLES = 1000
)(
    input  wire        clk,
    input  wire        rst,
    input  wire [7:0]  dividend_rnd,
    input  wire [7:0]  divisor_rnd,
    input  wire        sign_rnd,
    input  wire        res_ready_rnd,
    input  wire        res_valid_opt,
    input  wire        res_valid_unopt,
    input  wire [15:0] result_opt,
    input  wire [15:0] result_unopt,

    output reg [7:0]   dividend,
    output reg [7:0]   divisor,
    output reg         sign,
    output reg         opn_valid,
    output reg         res_ready,

    output reg         busy,
    output reg [31:0]  cycles,
    output reg [31:0]  ops_issued,
    output reg [31:0]  ops_done_opt,
    output reg [31:0]  ops_done_unopt,
    output reg [31:0]  errors,
    output reg [31:0]  wait_cycles,

    output reg [15:0]  result_opt_latched,
    output reg [15:0]  result_unopt_latched,
    output reg         got_opt,
    output reg         got_unopt,

    output reg         done
);

    function automatic [7:0] nz8(input [7:0] x);
        begin
            nz8 = (x == 8'h00) ? 8'h01 : x;
        end
    endfunction

    always @(posedge clk) begin
        if (rst) begin
            dividend   <= 8'd0;
            divisor    <= 8'd1;
            sign       <= 1'b0;
            opn_valid  <= 1'b0;
            res_ready  <= 1'b1;
            busy       <= 1'b0;
            cycles     <= 0;
            ops_issued <= 0;
            ops_done_opt   <= 0;
            ops_done_unopt <= 0;
            errors     <= 0;
            wait_cycles <= 0;
            done       <= 1'b0;
            got_opt    <= 1'b0;
            got_unopt  <= 1'b0;
            result_opt_latched   <= 16'h0;
            result_unopt_latched <= 16'h0;
        end else begin
            cycles    <= cycles + 1;
            res_ready <= res_ready_rnd;
            done      <= 1'b0;

            if (!busy && (ops_issued < TOTAL_OPS)) begin
                dividend   <= dividend_rnd;
                divisor    <= nz8(divisor_rnd);
                sign       <= sign_rnd;
                opn_valid  <= 1'b1;
                busy       <= 1'b1;
                ops_issued <= ops_issued + 1;
                got_opt    <= 1'b0;
                got_unopt  <= 1'b0;
                wait_cycles <= 0;
            end else begin
                opn_valid <= 1'b0;
            end

            if (busy) begin
                wait_cycles <= wait_cycles + 1;
            end

            if (res_valid_opt && res_ready && !got_opt) begin
                result_opt_latched <= result_opt;
                got_opt <= 1'b1;
                ops_done_opt <= ops_done_opt + 1;
            end

            if (res_valid_unopt && res_ready && !got_unopt) begin
                result_unopt_latched <= result_unopt;
                got_unopt <= 1'b1;
                ops_done_unopt <= ops_done_unopt + 1;
            end

            if (busy && got_opt && got_unopt) begin
                if (result_opt_latched !== result_unopt_latched) begin
                    errors <= errors + 1;
                end
                busy <= 1'b0;
            end

            if (busy && wait_cycles >= MAX_WAIT_CYCLES) begin
                errors <= errors + 1;
                busy <= 1'b0;
            end

            if (!busy && (ops_issued >= TOTAL_OPS) && (ops_done_opt >= TOTAL_OPS) && (ops_done_unopt >= TOTAL_OPS)) begin
                done <= 1'b1;
            end
        end
    end

endmodule


module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk; 

    reg rst = 1'b1;

    wire [7:0]  dividend, divisor;
    wire        sign, opn_valid;
    wire        res_valid_opt, res_valid_unopt;
    wire        res_ready;
    wire [15:0] result_opt, result_unopt;

    wire [7:0]  dividend_rnd, divisor_rnd;
    wire        sign_rnd, res_ready_rnd;

    wire        busy;
    integer     cycles;
    integer     ops_issued;
    integer     ops_done_opt;
    integer     ops_done_unopt;
    integer     errors;
    integer     wait_cycles;
    wire        done;
    
    wire [15:0] result_opt_latched;
    wire [15:0] result_unopt_latched;
    wire        got_opt, got_unopt;

    localparam TOTAL_OPS = 200;
    localparam MAX_WAIT_CYCLES = 1000;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst, dividend, divisor, sign, opn_valid,
                     res_ready, result_opt, result_unopt, res_valid_opt, res_valid_unopt,
                     busy, cycles, ops_issued, ops_done_opt, ops_done_unopt, errors, 
                     wait_cycles, done, got_opt, got_unopt);
    end

    initial begin
        rst = 1'b1;
        repeat (5) @(posedge clk);
        rst = 1'b0;
    end

    stimulus_gen stim1 (
        .clk           (clk),
        .dividend_rnd  (dividend_rnd),
        .divisor_rnd   (divisor_rnd),
        .sign_rnd      (sign_rnd),
        .res_ready_rnd (res_ready_rnd)
    );

    opt_model dut_opt (
        .clk       (clk),
        .rst       (rst),
        .dividend  (dividend),
        .divisor   (divisor),
        .sign      (sign),
        .opn_valid (opn_valid),
        .res_valid (res_valid_opt),
        .res_ready (res_ready),
        .result    (result_opt)
    );

    unopt_model dut_unopt (
        .clk       (clk),
        .rst       (rst),
        .dividend  (dividend),
        .divisor   (divisor),
        .sign      (sign),
        .opn_valid (opn_valid),
        .res_valid (res_valid_unopt),
        .res_ready (res_ready),
        .result    (result_unopt)
    );

    stimulus_control_fsm #(
        .TOTAL_OPS(TOTAL_OPS),
        .MAX_WAIT_CYCLES(MAX_WAIT_CYCLES)
    ) fsm (
        .clk(clk),
        .rst(rst),
        .dividend_rnd(dividend_rnd),
        .divisor_rnd(divisor_rnd),
        .sign_rnd(sign_rnd),
        .res_ready_rnd(res_ready_rnd),
        .res_valid_opt(res_valid_opt),
        .res_valid_unopt(res_valid_unopt),
        .result_opt(result_opt),
        .result_unopt(result_unopt),
        .dividend(dividend),
        .divisor(divisor),
        .sign(sign),
        .opn_valid(opn_valid),
        .res_ready(res_ready),
        .busy(busy),
        .cycles(cycles),
        .ops_issued(ops_issued),
        .ops_done_opt(ops_done_opt),
        .ops_done_unopt(ops_done_unopt),
        .errors(errors),
        .wait_cycles(wait_cycles),
        .result_opt_latched(result_opt_latched),
        .result_unopt_latched(result_unopt_latched),
        .got_opt(got_opt),
        .got_unopt(got_unopt),
        .done(done)
    );

    reg prev_got_opt, prev_got_unopt;
    reg prev_busy;

    always @(posedge clk) begin
        if (rst) begin
            prev_got_opt <= 1'b0;
            prev_got_unopt <= 1'b0;
            prev_busy <= 1'b0;
        end else begin
            prev_got_opt <= got_opt;
            prev_got_unopt <= got_unopt;
            prev_busy <= busy;

            if (opn_valid && !prev_busy) begin
                $display("Time=%0t | Cyc=%0d | Op %0d ISSUED | divd=%0d (0x%02h) divs=%0d (0x%02h) sign=%b",
                         $time, cycles, ops_issued,
                         $signed(dividend), dividend, $signed(divisor), divisor, sign);
            end

            if (got_opt && !prev_got_opt) begin
                $display("Time=%0t | Cyc=%0d | Op %0d OPT DONE | result=%04h | after %0d cycles",
                         $time, cycles, ops_done_opt, result_opt_latched, wait_cycles);
            end

            if (got_unopt && !prev_got_unopt) begin
                $display("Time=%0t | Cyc=%0d | Op %0d UNOPT DONE | result=%04h | after %0d cycles",
                         $time, cycles, ops_done_unopt, result_unopt_latched, wait_cycles);
            end

            if (prev_busy && !busy && got_opt && got_unopt) begin
                if (result_opt_latched === result_unopt_latched) begin
                    $display("Time=%0t | Cyc=%0d | Op MATCH | opt=%04h unopt=%04h",
                             $time, cycles, result_opt_latched, result_unopt_latched);
                end else begin
                    $display("Time=%0t | Cyc=%0d | Op MISMATCH | opt=%04h unopt=%04h",
                             $time, cycles, result_opt_latched, result_unopt_latched);
                end
            end

            if (prev_busy && !busy && wait_cycles >= MAX_WAIT_CYCLES) begin
                $display("Time=%0t | Cyc=%0d | Op TIMEOUT after %0d cycles | got_opt=%b got_unopt=%b",
                         $time, cycles, wait_cycles, got_opt, got_unopt);
            end
        end
    end

    always @(posedge clk) begin
        if (!rst && done) begin
            $finish;
        end
    end

    initial begin
        #10000000
        $display("TIMEOUT");
        $finish();
    end


    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, TOTAL_OPS);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule