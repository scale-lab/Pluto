// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input  wire        clk,
    output reg  [31:0] a,
    output reg  [31:0] b,
    output reg  [5:0]  aluc
);
    localparam [5:0] ADD  = 6'b100000,
                     ADDU = 6'b100001,
                     SUB  = 6'b100010,
                     SUBU = 6'b100011,
                     AND  = 6'b100100,
                     OR   = 6'b100101,
                     XOR  = 6'b100110,
                     NOR  = 6'b100111,
                     SLT  = 6'b101010,
                     SLTU = 6'b101011,
                     SLL  = 6'b000000,
                     SRL  = 6'b000010,
                     SRA  = 6'b000011,
                     SLLV = 6'b000100,
                     SRLV = 6'b000110,
                     SRAV = 6'b000111,
                     JR   = 6'b001000,
                     LUI  = 6'b001111;

    function [5:0] pick_aluc(input integer r);
        integer idx;
        begin
            idx = r % 18;
            case (idx)
                0:  pick_aluc = ADD;
                1:  pick_aluc = ADDU;
                2:  pick_aluc = SUB;
                3:  pick_aluc = SUBU;
                4:  pick_aluc = AND;
                5:  pick_aluc = OR;
                6:  pick_aluc = XOR;
                7:  pick_aluc = NOR;
                8:  pick_aluc = SLT;
                9:  pick_aluc = SLTU;
                10: pick_aluc = SLL;
                11: pick_aluc = SRL;
                12: pick_aluc = SRA;
                13: pick_aluc = SLLV;
                14: pick_aluc = SRLV;
                15: pick_aluc = SRAV;
                16: pick_aluc = JR;
                default: pick_aluc = LUI;
            endcase
        end
    endfunction

    initial begin
        a    = 32'd0;
        b    = 32'd0;
        aluc = AND;
    end

    always @(posedge clk) begin
        a    <= $random;
        b    <= $random;
        aluc <= pick_aluc($random);
    end
endmodule

module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk;

    wire [31:0] a, b;
    wire [5:0]  aluc;

    wire [31:0] r_opt;
    wire        zero_opt, carry_opt, neg_opt, ovf_opt, flag_opt;

    wire [31:0] r_unopt;
    wire        zero_unopt, carry_unopt, neg_unopt, ovf_unopt, flag_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, a, b, aluc,
                     r_opt, zero_opt, carry_opt, neg_opt, ovf_opt, flag_opt,
                     r_unopt, zero_unopt, carry_unopt, neg_unopt, ovf_unopt, flag_unopt);
    end

    stimulus_gen stim1 (
        .clk (clk),
        .a   (a),
        .b   (b),
        .aluc(aluc)
    );

    opt_model opt_model (
        .a(a), .b(b), .aluc(aluc),
        .r(r_opt), .zero(zero_opt), .carry(carry_opt),
        .negative(neg_opt), .overflow(ovf_opt), .flag(flag_opt)
    );

    unopt_model unopt_model (
        .a(a), .b(b), .aluc(aluc),
        .r(r_unopt), .zero(zero_unopt), .carry(carry_unopt),
        .negative(neg_unopt), .overflow(ovf_unopt), .flag(flag_unopt)
    );

    wire tb_match;
    assign tb_match = ({r_opt, zero_opt, carry_opt, neg_opt, ovf_opt, flag_opt} ===
                       {r_unopt, zero_unopt, carry_unopt, neg_unopt, ovf_unopt, flag_unopt});

    always @(posedge clk) begin
        clocks = clocks + 1;
        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | aluc=%06b | a=%8h b=%8h",
                 $time, clocks, aluc, a, b);
        $display(" opt: r=%8h Z=%0b C=%0b N=%0b V=%0b F=%0b",
                 r_opt, zero_opt, carry_opt, neg_opt, ovf_opt, flag_opt);
        $display("unpt: r=%8h Z=%0b C=%0b N=%0b V=%0b F=%0b",
                 r_unopt, zero_unopt, carry_unopt, neg_unopt, ovf_unopt, flag_unopt);
        $display(" match=%b", tb_match);
        $display("------------------------------");

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %1d out of %1d samples", errors, clocks);
            if (errors)
                $display("First mismatch at %0d ps", errortime);
            $display("Simulation finished at %0d ps", $time);
            $finish;
        end
    end

    initial begin
        #1000000
        $display("TIMEOUT");
        $finish();
    end

endmodule
