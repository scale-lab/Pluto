// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.

`timescale 1 ps / 1 ps

module stimulus_gen #(
    parameter int DATA_WIDTH = 32,
    parameter int DIRECTED_PERIOD = 16  
) (
    input  logic                 clk,
    output logic [DATA_WIDTH-1:0] din
);

    int unsigned cycle;

    function automatic logic [DATA_WIDTH-1:0] directed_vec(input int unsigned idx);
        logic [DATA_WIDTH-1:0] v;
        v = '0;

        case (idx % 16)
            0:  v = '0;                                  

            1:  v = (DATA_WIDTH >= 1)  ? (logic'(1) << 0)  : '0;   // CTZ=0
            2:  v = (DATA_WIDTH >= 2)  ? (logic'(1) << 1)  : '0;   // CTZ=1
            3:  v = (DATA_WIDTH >= 4)  ? (logic'(1) << 2)  : '0;   // CTZ=2
            4:  v = (logic'(1) << (DATA_WIDTH-1));                 // CTZ=DATA_WIDTH-1

            5:  v = {{(DATA_WIDTH-4){1'b0}}, 4'h2};        // ...0010 => CTZ=1
            6:  v = {{(DATA_WIDTH-8){1'b0}}, 8'h10};       // ...00010000 => CTZ=4
            7:  v = {{(DATA_WIDTH-8){1'b0}}, 8'h80};       // ...1000_0000 => CTZ=7

            8:  begin
                    v = '0;
                    if (DATA_WIDTH >= 24) v[23:20] = 4'hF;
                end

            9:  begin
                    v = '0;
                    if (DATA_WIDTH >= 8) v[7:3] = 5'b1_1111; // 0b11111_000
                end

            10: v = {DATA_WIDTH{1'b1}};                    // CTZ=0
            11: v = {DATA_WIDTH{1'b0}};                    // CTZ=DATA_WIDTH (repeat)
            12: v = {DATA_WIDTH{1'b1}} & ~logic'(1);       // ...1110 => CTZ=1

            13: v = (logic'($random) << 1);                // at least 1 trailing zero
            14: v = (logic'($random) << 3);                // at least 3 trailing zeros
            15: v = logic'($random);

            default: v = logic'($random);
        endcase

        return v;
    endfunction

    initial begin
        din   = '0;
        cycle = 0;
    end

    always_ff @(posedge clk) begin
        cycle <= cycle + 1;

        if ((cycle % DIRECTED_PERIOD) == 0) begin
            din <= directed_vec(cycle / DIRECTED_PERIOD);
        end else begin
            din <= logic'($random);
        end
    end

endmodule


module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk;

    wire [5:0] dout_opt, dout_unopt;
    wire [31:0] din;

    integer errors = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, din, dout_opt, dout_unopt);
    end

    stimulus_gen stimulus (
        .clk(clk),
        .din(din)
    );

    wire tb_match;
    assign tb_match = (dout_opt === dout_unopt);

    opt_model opt_model (
        .din(din),
        .dout(dout_opt)
    );

    unopt_model unopt_model (
        .din(din),
        .dout(dout_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;
        if (!tb_match) begin
            errors = errors + 1;
        end
        
        $display("Time=%0t | Cycle=%0d | din=%h | opt=%h | unopt=%h | match=%b",
            $time, clocks, din, dout_opt, dout_unopt, tb_match);

        if (clocks >= total_cycles) begin
            $finish;
        end
    end

    initial begin
        #1000000
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule
