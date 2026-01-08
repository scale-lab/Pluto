// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input clk,
    input resetn,
    output reg [2:0] din,
    output reg sortit
);
    integer test_case = 0;
    reg [2:0] test_values [0:7];
    
    integer clk_count = 0;
    
    always @(posedge clk) begin
        if (resetn) clk_count = clk_count + 1;
    end
    
    initial begin
        sortit = 0;
        din = 0;
        
        wait(resetn);
        
        test_case = 1;
        repeat(8) @(posedge clk) begin
            din = $random;
            $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
        end
        @(posedge clk) sortit = 1; 
        repeat(10) @(posedge clk); 
        
        test_case = 2;
        sortit = 0; 
        repeat(8) @(posedge clk) begin
            din = 3'b101; 
            $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
        end
        @(posedge clk) sortit = 1; 
        repeat(10) @(posedge clk);
        
        test_case = 3;
        sortit = 0; 
        din = 7;
        repeat(8) @(posedge clk) begin
            $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
            din = din - 1;
            if (din == 0) din = 7; 
        end
        @(posedge clk) sortit = 1; 
        repeat(10) @(posedge clk); 
        
        test_case = 4;
        sortit = 0; 
        din = 0;
        repeat(8) @(posedge clk) begin
            $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
            din = din + 1;
        end
        @(posedge clk) sortit = 1; 
        repeat(10) @(posedge clk); 
        
        test_case = 5;
        sortit = 0; 
        test_values = '{3'b001, 3'b111, 3'b010, 3'b110, 3'b011, 3'b101, 3'b100, 3'b000};
        for (int i = 0; i < 8; i++) begin
            @(posedge clk) begin
                din = test_values[i];
                $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
            end
        end
        @(posedge clk) sortit = 1; 
        repeat(10) @(posedge clk); 
        
        test_case = 6;
        sortit = 0; 
        for (int i = 0; i < 8; i++) begin
            @(posedge clk) begin
                din = (i % 2 == 0) ? 3'b000 : 3'b111;
                $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
            end
        end
        @(posedge clk) sortit = 1; 
        repeat(10) @(posedge clk); 
        
        test_case = 7;
        sortit = 0; 
        for (int i = 0; i < 4; i++) begin
            @(posedge clk) begin
                din = i;
                $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
            end
        end
        @(posedge clk) sortit = 1; 
        repeat(5) @(posedge clk); 
        
        test_case = 8;
        sortit = 0;
        for (int i = 0; i < 8; i++) begin
            @(posedge clk) begin
                din = 7 - i; 
                $display("Test Case %0d: Loading value: %b (decimal: %0d)", test_case, din, din);
            end
        end
        @(posedge clk) sortit = 1; 
        @(posedge clk) sortit = 0;
        @(posedge clk) begin
            din = 3'b111; 
            $display("Test Case %0d: Loading extra value: %b", test_case, din);
        end
        @(posedge clk) sortit = 1; 
        repeat(10) @(posedge clk);
    end
endmodule

module tb();

    reg clk = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;
    initial begin
        #10 resetn = 1;
    end

    wire [24:0] dout_opt, dout_unopt;

    integer errors = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, dout_opt, dout_unopt);
    end

    wire tb_match;
    assign tb_match = (dout_opt === dout_unopt);

    wire [2:0] din;
    wire sortit;

    stimulus_gen stim_gen (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .sortit(sortit)
    );

    opt_model #(3) opt_model_inst (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .sortit(sortit),
        .dout(dout_opt)
    );

    unopt_model #(3) unopt_model_inst (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .sortit(sortit),
        .dout(dout_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;
        #1;
        if (!tb_match) begin
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | resetn=%b | din=%b | sortit=%b | opt=%h | unopt=%h | match=%b",
            $time, clocks, resetn, din, sortit, dout_opt, dout_unopt, tb_match);

        if (clocks >= total_cycles) begin			
            $finish;
        end
    end

    initial begin
      #100000
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule