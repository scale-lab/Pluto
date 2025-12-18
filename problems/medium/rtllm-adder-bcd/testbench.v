// Verilog-2001
`timescale 1 ps/1 ps // time unit and precision for simulator

// ----------------- Random stimulus generator (BCD) -----------------
module stimulus_gen (
    input  wire       clk,
    output reg  [3:0] A,
    output reg  [3:0] B,
    output reg        Cin
);
    // Map $random to a BCD digit 0..9 without SV features
    function [3:0] to_bcd;
        integer r;
        begin
            r = $random;
            to_bcd = r[3:0];              // 0..15
            if (to_bcd > 4'd9) to_bcd = to_bcd - 4'd10; // fold 10..15 -> 0..5
        end
    endfunction

    initial begin
        A   = 4'd0;
        B   = 4'd0;
        Cin = 1'b0;
    end

    always @(posedge clk) begin
        A   <= to_bcd();
        B   <= to_bcd();
        Cin <= $random;
    end
endmodule

// ----------------- Testbench -----------------
module tb();

    // ------------- Clock -------------
    reg clk = 0;
    initial forever #5 clk = ~clk; // 10 ps period

    // ------------- DUT I/O nets -------------
    wire [3:0] A, B;
    wire       Cin;

    wire [3:0] Sum_opt,   Sum_unopt;
    wire       Cout_opt,  Cout_unopt;

    // ------------- Scoreboarding / metrics -------------
    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    // ------------- Wave dump -------------
    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, A, B, Cin, Sum_opt, Cout_opt, Sum_unopt, Cout_unopt);
    end

    // ------------- Match check -------------
    wire tb_match;
    assign tb_match = ({Cout_opt,  Sum_opt}  ===
                       ({Cout_unopt, Sum_unopt}));

    // ------------- Stimulus -------------
    stimulus_gen stim1 (
        .clk (clk),
        .A   (A),
        .B   (B),
        .Cin (Cin)
    );

    // ------------- DUTs -------------
    opt_model dut_opt (
        .A   (A),
        .B   (B),
        .Cin (Cin),
        .Sum (Sum_opt),
        .Cout(Cout_opt)
    );

    // NOTE: Provide your own unoptimized version with same interface.
    unopt_model dut_unopt (
        .A   (A),
        .B   (B),
        .Cin (Cin),
        .Sum (Sum_unopt),
        .Cout(Cout_unopt)
    );

    // ------------- Monitor & finish conditions -------------
    always @(posedge clk) begin
        clocks = clocks + 1;

        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | A=%1d B=%1d Cin=%b",
                 $time, clocks, A, B, Cin);
        $display(" opt:  Sum=%1d Cout=%b",  Sum_opt,   Cout_opt);
        $display(" unpt: Sum=%1d Cout=%b",  Sum_unopt,  Cout_unopt);
        $display(" match=%b", tb_match);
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
