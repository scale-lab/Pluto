// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen #(parameter WIDTH=32) (
    input  wire                 clk,
    input  wire                 resetn,
    output reg  [WIDTH-1:0]     a,
    output reg  [WIDTH-1:0]     b
);

    reg sgn_a, sgn_b;
    reg [WIDTH-2:0] mag_a, mag_b;
    reg [63:0] rnd64_a, rnd64_b;

    initial begin
        a = {WIDTH{1'b0}};
        b = {WIDTH{1'b0}};
    end

    always @(posedge clk) begin
        if (!resetn) begin
            a <= {WIDTH{1'b0}};
            b <= {WIDTH{1'b0}};
        end
        else begin
            sgn_a = $random;
            rnd64_a = {$random, $random};
            mag_a = rnd64_a[WIDTH-2:0];
            if (mag_a == {(WIDTH-1){1'b0}})
                sgn_a = 1'b0;
            a <= {sgn_a, mag_a};
            
            sgn_b = $random;
            rnd64_b = {$random, $random};
            mag_b = rnd64_b[WIDTH-2:0];
            if (mag_b == {(WIDTH-1){1'b0}})
                sgn_b = 1'b0;
            b <= {sgn_b, mag_b};
        end
    end
endmodule

module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk;

    localparam N                = 32;
    localparam TOTAL_VECTORS    = 200;

    reg resetn = 0;
    wire [N-1:0] a, b;
    wire [N-1:0] c_opt, c_ref;

    integer errors = 0;
    integer clocks = 0;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, a, b, c_opt, c_ref);
    end

    wire tb_match = (c_opt === c_ref);

    stimulus_gen #(N) stim (
        .clk     (clk),
        .resetn  (resetn),
        .a       (a),
        .b       (b)
    );

    opt_model #(.Q(15), .N(N)) dut_opt (
        .a(a), .b(b), .c(c_opt)
    );

    unopt_model #(.Q(15), .N(N)) dut_ref (
        .a(a), .b(b), .c(c_ref)
    );

    initial begin
        resetn = 0;
        #20 resetn = 1;
    end

    always @(posedge clk) begin
        if (resetn) begin
            clocks = clocks + 1;

            if (!tb_match) begin
                errors = errors + 1;
            end

            $display("Time=%0t | Cycle=%0d | a=%h | b=%h | opt=%h | ref=%h | match=%b |",
                     $time, clocks, a, b, c_opt, c_ref, tb_match);

            if (clocks >= TOTAL_VECTORS) begin
                $finish;
            end
        end
    end

    initial begin
        #10000000;
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule