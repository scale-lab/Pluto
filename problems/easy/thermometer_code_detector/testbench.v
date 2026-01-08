// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree. 
`timescale 1 ps / 1 ps

module stimulus_gen (
    input  wire       clk,
    output reg [7:0]   codeIn
);
    reg [7:0] test_patterns [0:11];
    integer pattern_index = 0;

    initial begin
        test_patterns[0]  = 8'b00000000;  
        test_patterns[1]  = 8'b11111111;  
        test_patterns[2]  = 8'b00000001;
        test_patterns[3]  = 8'b00000011; 
        test_patterns[4]  = 8'b11100000;  
        test_patterns[5]  = 8'b10000000; 
        test_patterns[6]  = 8'b01010101;  
        test_patterns[7]  = 8'b10101010;  
        test_patterns[8]  = 8'b10001000;  
        test_patterns[9]  = 8'b01100110;  
        test_patterns[10] = 8'b00110100;
        test_patterns[11] = 8'b11011011; 
        codeIn = 8'h00;
    end

    always @(posedge clk) begin
        if (pattern_index < 12) begin
            codeIn <= test_patterns[pattern_index];
            pattern_index <= pattern_index + 1;
        end else begin
            codeIn <= $random;
        end
    end
endmodule


module tb();
    reg clk = 0;
    initial forever #5 clk = ~clk;

    wire [7:0] codeIn;
    wire isThermometer_opt, isThermometer_unopt;
    
    integer errors = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, codeIn, isThermometer_opt, isThermometer_unopt);
    end

    stimulus_gen stimulus (
        .clk(clk),
        .codeIn(codeIn)
    );

    opt_model opt_model (
        .codeIn(codeIn),
        .isThermometer(isThermometer_opt)
    );
    
    unopt_model unopt_model (
        .codeIn(codeIn),
        .isThermometer(isThermometer_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;

        if (isThermometer_opt !== isThermometer_unopt) begin
            errors = errors + 1;
        end
        
        $display("Time=%0t  | codeIn=%h | opt=%b | unopt=%b | match=%b",
                 $time, codeIn,
                 isThermometer_opt, isThermometer_unopt,
                 (isThermometer_opt === isThermometer_unopt));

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
