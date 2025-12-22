// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    output reg [31:0] din
);
    reg [31:0] onehot_patterns [0:31];  
    reg [31:0] multi_bit_patterns [0:15]; 
    integer pattern_index;

    initial begin
        for (pattern_index = 0; pattern_index < 32; pattern_index = pattern_index + 1) begin
            onehot_patterns[pattern_index] = (32'h1 << pattern_index);
        end
        
        multi_bit_patterns[0] = 32'h00000000; 
        multi_bit_patterns[1] = 32'h00000003; 
        multi_bit_patterns[2] = 32'h00000005; 
        multi_bit_patterns[3] = 32'h0000000A; 
        multi_bit_patterns[4] = 32'h00010001; 
        multi_bit_patterns[5] = 32'h80000001; 
        multi_bit_patterns[6] = 32'hFFFFFFFF;
        multi_bit_patterns[7] = 32'h55555555; 
        multi_bit_patterns[8] = 32'hAAAAAAAA; 
        multi_bit_patterns[9] = 32'h33333333; 
        multi_bit_patterns[10] = 32'h88888888;
        multi_bit_patterns[11] = 32'h00000030; 
        multi_bit_patterns[12] = 32'h00300000; 
        multi_bit_patterns[13] = 32'hC0000000; 
        multi_bit_patterns[14] = 32'h10001000;
        multi_bit_patterns[15] = 32'h80000100; 

        din = 0;
        
        for (pattern_index = 0; pattern_index < 32; pattern_index = pattern_index + 1) begin
            #10 din = onehot_patterns[pattern_index];
        end
        
        for (pattern_index = 0; pattern_index < 16; pattern_index = pattern_index + 1) begin
            #10 din = multi_bit_patterns[pattern_index];
        end
        
        repeat(152) begin
            #10 din = $random;
        end
    end
endmodule


module tb();
    reg [31:0] din;
    wire onehot_opt, onehot_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, din, onehot_opt, onehot_unopt);
    end

    wire tb_match;
    assign tb_match = (onehot_opt === onehot_unopt);

    stimulus_gen stimulus (
        .din(din)
    );

    opt_model opt_model (
        .din(din),
        .onehot(onehot_opt)
    );

    unopt_model unopt_model (
        .din(din),
        .onehot(onehot_unopt)
    );

    always @(din) begin
        clocks = clocks + 1;
        #1;
        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | din=%h | opt=%b | unopt=%b | match=%b",
                 $time, din, onehot_opt, onehot_unopt, tb_match);

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %1d out of %1d samples", errors, clocks);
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
