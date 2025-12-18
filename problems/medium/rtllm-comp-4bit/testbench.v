// Verilog-2001
`timescale 1 ps/1 ps // time unit and precision for simulator

// ----------------- Stimulus Generator -----------------
module stimulus_gen (
    input  wire       clk,
    output reg  [3:0] A,
    output reg  [3:0] B
);
    initial begin
        A = 4'b0000;
        B = 4'b0000;
    end

    always @(posedge clk) begin
        // Randomize inputs each cycle (mask to 4 bits)
        A <= $random;
        B <= $random;
    end
endmodule



// ----------------- Testbench -----------------
module tb();

    // ------------- Clock -------------
    reg clk = 0;
    initial forever #5 clk = ~clk; // 10 ps period

    // ------------- DUT I/O nets -------------
    wire [3:0] A;
    wire [3:0] B;

    wire A_greater_opt,  A_equal_opt,  A_less_opt;
    wire A_greater_unopt, A_equal_unopt, A_less_unopt;

    // ------------- Scoreboarding / metrics -------------
    integer errors       = 0;
    integer errortime    = 0;
    integer clocks       = 0;
    integer total_cycles = 256;

    // ------------- Wave dump -------------
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, A, B,
                     A_greater_opt,  A_equal_opt,  A_less_opt,
                     A_greater_unopt, A_equal_unopt, A_less_unopt);
    end

    // ------------- Match check -------------
    wire tb_match;
    assign tb_match = (A_greater_opt  === A_greater_unopt) &&
                      (A_equal_opt    === A_equal_unopt)   &&
                      (A_less_opt     === A_less_unopt);

    // ------------- Stimulus -------------
    stimulus_gen stim1 (
        .clk (clk),
        .A   (A),
        .B   (B)
    );

    // ------------- DUTs -------------
    // Optimized model (yours)
    opt_model dut_opt (
        .A         (A),
        .B         (B),
        .A_greater (A_greater_opt),
        .A_equal   (A_equal_opt),
        .A_less    (A_less_opt)
    );

    // Reference model
    unopt_model dut_unopt (
        .A         (A),
        .B         (B),
        .A_greater (A_greater_unopt),
        .A_equal   (A_equal_unopt),
        .A_less    (A_less_unopt)
    );

    // ------------- Monitor & finish conditions -------------
    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | A=%0d (%04b) B=%0d (%04b) | opt:{G=%b E=%b L=%b} unopt:{G=%b E=%b L=%b} | match=%b",
                 $time, clocks, A, A, B, B,
                 A_greater_opt, A_equal_opt, A_less_opt,
                 A_greater_unopt, A_equal_unopt, A_less_unopt,
                 tb_match);
        $display("------------------------------");

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
			$display("Total mismatches: %1d out of %1d samples", errors, clocks);
            $display("First mismatch time: %0d ps", (errors > 0) ? errortime : -1);
            $display("Simulation finished at %0d ps", $time);
            $finish;
        end
    end

    // Safety timeout
    initial begin
        #1000000
        $display("TIMEOUT");
        $finish();
    end

endmodule
