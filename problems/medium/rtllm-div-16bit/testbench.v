// Verilog-2001
`timescale 1 ps/1 ps // time unit and precision for simulator

// ----------------- Random stimulus generator -----------------
module stimulus_gen_div (
    input  wire        clk,
    output reg  [15:0] A,
    output reg  [7:0]  B
);
    integer tmp;

    initial begin
        A = 16'h0000;
        B = 8'h01; // avoid zero divisor on reset
    end

    always @(posedge clk) begin
        // 16-bit dividend
        A <= $random;

        // 8-bit non-zero divisor
        tmp = $random;
        if ((tmp & 8'hFF) == 8'h00) tmp = 8'h01;
        B <= tmp[7:0];
    end
endmodule

// ----------------- Testbench -----------------
module tb();

    // ------------- Clock -------------
    reg clk = 0;
    initial forever #5 clk = ~clk; // 10 ps period

    // ------------- DUT I/O nets -------------
    wire [15:0] A;
    wire [7:0]  B;

    wire [15:0] q_opt, q_unopt;   // quotient
    wire [15:0] r_opt, r_unopt;   // remainder (low 8 bits used)

    // ------------- Scoreboarding / metrics -------------
    integer errors      = 0;
    integer errortime   = 0;
    integer clocks      = 0;
    integer total_cycles = 200;

    // ------------- Wave dump -------------
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, A, B, q_opt, r_opt, q_unopt, r_unopt);
    end

    // ------------- Match check -------------
    wire tb_match;
    assign tb_match = ({q_opt, r_opt} === {q_unopt, r_unopt});

    // ------------- Optional golden checks (enabled when B!=0) -------------
    // Uncomment these if you want extra functional assertions.
    // wire good_remainder_opt   = (B != 0) ? (r_opt[7:0] < B) : 1'b1;
    // wire good_identity_opt    = (B != 0) ? ((q_opt * B + r_opt[7:0]) == A) : 1'b1;
    // wire good_remainder_unopt = (B != 0) ? (r_unopt[7:0] < B) : 1'b1;
    // wire good_identity_unopt  = (B != 0) ? ((q_unopt * B + r_unopt[7:0]) == A) : 1'b1;

    // ------------- Stimulus -------------
    stimulus_gen_div stim1 (
        .clk (clk),
        .A   (A),
        .B   (B)
    );

    // ------------- DUTs -------------
    // Optimized divider under test
    opt_model dut_opt (
        .A     (A),
        .B     (B),
        .result(q_opt),
        .odd   (r_opt)
    );

    // Reference / unoptimized divider for comparison
    unopt_model dut_unopt (
        .A     (A),
        .B     (B),
        .result(q_unopt),
        .odd   (r_unopt)
    );

    // ------------- Monitor & finish conditions -------------
    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | A=%04h B=%02h | opt={Q=%04h,R=%04h} unopt={Q=%04h,R=%04h} | match=%b",
                 $time, clocks, A, B, q_opt, r_opt, q_unopt, r_unopt, tb_match);
        $display("------------------------------");

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %0d out of %0d samples", errors, clocks);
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
