// Verilog-2001
`timescale 1 ps/1 ps // time unit and precision for simulator

// ----------------- Random stimulus generator -----------------
module stimulus_gen_div (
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

    // Produce fresh random candidates every cycle
    always @(posedge clk) begin
        dividend_rnd  <= $random;
        // Avoid divisor==0 to sidestep undefined behavior
        divisor_rnd   <= ($random == 0) ? 8'h01 : $random;
        sign_rnd      <= $random;
        // Random back-pressure on result channel
        res_ready_rnd <= $random;
    end
endmodule

// ----------------- Testbench -----------------
module tb();

    // ------------- Clock -------------
    reg clk = 0;
    initial forever #5 clk = ~clk; // 10 ps period

    // ------------- DUT I/O nets -------------
    // We'll latch inputs when we issue an op (1-cycle opn_valid pulse)
    reg         rst = 1'b1;
    reg  [7:0]  dividend = 8'd0;
    reg  [7:0]  divisor  = 8'd1;
    reg         sign     = 1'b0;
    reg         opn_valid = 1'b0;

    wire        res_valid_opt, res_valid_unopt;
    reg         res_ready;  // driven from stimulus/back-pressure
    wire [15:0] result_opt, result_unopt;

    // ------------- Scoreboarding / metrics -------------
    integer errors      = 0;
    integer errortime   = 0;
    integer cycles      = 0;
    integer ops_issued  = 0;
    integer ops_done    = 0;
    integer TOTAL_OPS   = 200;     // number of successful operations to complete

    // ------------- Wave dump -------------
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst, dividend, divisor, sign, opn_valid,
                     res_ready, result_opt, result_unopt, res_valid_opt, res_valid_unopt);
    end

    // ------------- Random stimulus source -------------
    wire [7:0]  dividend_rnd, divisor_rnd;
    wire        sign_rnd, res_ready_rnd;

    stimulus_gen_div stim1 (
        .clk           (clk),
        .dividend_rnd  (dividend_rnd),
        .divisor_rnd   (divisor_rnd),
        .sign_rnd      (sign_rnd),
        .res_ready_rnd (res_ready_rnd)
    );

    // ------------- Simple issue/accept control -------------
    // We issue a new op when we're not currently waiting for a result.
    // Track "busy" based on op issued vs result accepted.
    reg busy = 1'b0;

    // Gate to prevent divide-by-zero
    function automatic [7:0] nz8(input [7:0] x);
        begin
            nz8 = (x == 8'h00) ? 8'h01 : x;
        end
    endfunction

    // ------------- DUTs -------------
    // Optimized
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

    // Reference / unoptimized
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

    // ------------- Reset sequence -------------
    initial begin
        rst = 1'b1;
        repeat (5) @(posedge clk);
        rst = 1'b0;
    end

    // ------------- Main driver / scoreboard -------------
    // Op issue: pulse opn_valid for 1 cycle when not busy.
    // Result accept: when both res_valid are asserted and res_ready is 1.
    wire both_valid = res_valid_opt & res_valid_unopt;
    wire mismatch_valid = res_valid_opt ^ res_valid_unopt; // misaligned valid pulses
    wire match_results = (result_opt === result_unopt);

    always @(posedge clk) begin
        cycles <= cycles + 1;

        // Back-pressure from stimulus
        res_ready <= res_ready_rnd;

        // Issue a new operation if not busy and we still need more ops
        if (!rst && !busy && (ops_issued < TOTAL_OPS)) begin
            // Latch operands/sign from random source (ensure divisor!=0)
            dividend  <= dividend_rnd;
            divisor   <= nz8(divisor_rnd);
            sign      <= sign_rnd;

            // One-cycle pulse
            opn_valid <= 1'b1;
            busy      <= 1'b1;
            ops_issued <= ops_issued + 1;
        end else begin
            opn_valid <= 1'b0;
        end

        // Check for misaligned valid flags (shouldn't happen if both DUTs match protocol)
        if (mismatch_valid) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        // When both present result and the sink is ready, compare and consume
        if (both_valid && res_ready) begin
            if (!match_results) begin
                if (errors == 0) errortime = $time;
                errors = errors + 1;
            end
            ops_done <= ops_done + 1;
            busy     <= 1'b0; // ready to issue next op next cycle
        end

        // Per-cycle log
        $display("Time=%0t | Cyc=%0d | opn_valid=%b busy=%b | in: divd=%0d (0x%02h) divs=%0d (0x%02h) sign=%b | opt.res_valid=%b unopt.res_valid=%b res_ready=%b | opt.res=%04h  unopt.res=%04h | match=%b",
                 $time, cycles, opn_valid, busy,
                 $signed(dividend), dividend, $signed(divisor), divisor, sign,
                 res_valid_opt, res_valid_unopt, res_ready,
                 result_opt, result_unopt, match_results);
        $display("------------------------------");

        // Finish when we've accepted TOTAL_OPS results
        if (ops_done >= TOTAL_OPS) begin
            $display("Simulation completed.");
            $display("Ops issued: %0d, Ops completed: %0d", ops_issued, ops_done);
			$display("Total mismatches: %1d out of %1d samples", errors, 10);
            $display("Simulation finished at %0d ps", $time);
            $finish;
        end
    end

    // ------------- Hard timeout guard -------------
    initial begin
        #1000000
        $display("TIMEOUT");
        $finish();
    end

endmodule
