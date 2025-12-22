// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input clk,
    input rst,
    output reg test_rst,
    output reg fast_mode
);

    initial begin
        test_rst = 1;
        fast_mode = 0;
        #100 test_rst = 0;  
        
        #10000 fast_mode = 1;  
        
        #50000 test_rst = 1;
        #50 test_rst = 0;
        
        #100000 fast_mode = 0; 
    end
    
endmodule

module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk; 
    
    wire test_rst;
    wire fast_mode;
    wire [5:0] hours_opt, mins_opt, secs_opt;
    wire [5:0] hours_unopt, mins_unopt, secs_unopt;
    
    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 100000;  

    reg [5:0] prev_secs = 0;
    reg [5:0] prev_mins = 0;
    reg [5:0] prev_hours = 0;
    
    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, test_rst, hours_opt, mins_opt, secs_opt, 
                  hours_unopt, mins_unopt, secs_unopt);
    end
    
    wire tb_match;
    assign tb_match = ({hours_opt, mins_opt, secs_opt} === 
                       {hours_unopt, mins_unopt, secs_unopt});
    
    stimulus_gen stim1 (
        .clk(clk),
        .rst(test_rst),
        .test_rst(test_rst),
        .fast_mode(fast_mode)
    );
    
    opt_model opt_calendar (
        .CLK(fast_mode ? clk : (clocks % 10 == 0)),  
        .RST(test_rst),
        .Hours(hours_opt),
        .Mins(mins_opt),
        .Secs(secs_opt)
    );
    
    unopt_model unopt_calendar (
        .CLK(fast_mode ? clk : (clocks % 10 == 0)),  
        .RST(test_rst),
        .Hours(hours_unopt),
        .Mins(mins_unopt),
        .Secs(secs_unopt)
    );
    
    always @(posedge clk) begin
        clocks = clocks + 1;
        
        if (!tb_match && !test_rst) begin  
            if (errors == 0) errortime = $time;
            errors = errors + 1;
            $display("ERROR at time %0t: Mismatch detected!", $time);
        end
        
        if ((clocks % 100 == 0) || 
            (secs_opt != prev_secs) || 
            (mins_opt != prev_mins) || 
            (hours_opt != prev_hours) ||
            !tb_match) begin
            
            $display("Time=%0t | Cycle=%0d | RST=%b | FastMode=%b", 
                     $time, clocks, test_rst, fast_mode);
            $display("  Optimized:   %02d:%02d:%02d", 
                     hours_opt, mins_opt, secs_opt);
            $display("  Unoptimized: %02d:%02d:%02d", 
                     hours_unopt, mins_unopt, secs_unopt);
            $display("  Match=%b", tb_match);
            
            if (!test_rst) begin
                if (secs_opt > 59) 
                    $display("  WARNING: Invalid seconds value: %d", secs_opt);
                if (mins_opt > 59) 
                    $display("  WARNING: Invalid minutes value: %d", mins_opt);
                if (hours_opt > 23) 
                    $display("  WARNING: Invalid hours value: %d", hours_opt);
                    
                if (prev_secs == 59 && secs_opt != 0 && !test_rst)
                    $display("  WARNING: Seconds rollover failed!");
                if (prev_secs == 59 && prev_mins == 59 && mins_opt != 0 && !test_rst)
                    $display("  WARNING: Minutes rollover failed!");
                if (prev_secs == 59 && prev_mins == 59 && prev_hours == 23 && hours_opt != 0 && !test_rst)
                    $display("  WARNING: Hours rollover failed!");
            end
            
            $display("------------------------------");
            
            prev_secs = secs_opt;
            prev_mins = mins_opt;
            prev_hours = hours_opt;
        end
        
        if (secs_opt == 59 && mins_opt == 59) begin
            $display("BOUNDARY: Approaching hour change at %02d:%02d:%02d", 
                     hours_opt, mins_opt, secs_opt);
        end
        
        if (hours_opt == 23 && mins_opt == 59 && secs_opt == 59) begin
            $display("BOUNDARY: Approaching midnight rollover!");
        end
        
        if (clocks >= total_cycles) begin
            $display("\nSimulation completed.");
            $display("Total mismatches: %1d out of %1d samples", errors, clocks);
            if (errors == 0) begin
                $display("SUCCESS: Both implementations match perfectly!");
            end else begin
                $display("FAILURE: First error occurred at %0d ps", errortime);
            end
            $display("Final time: %02d:%02d:%02d", hours_opt, mins_opt, secs_opt);
            $display("Simulation finished at %0d ps", $time);
            $finish;
        end
    end
    
    initial begin
        #10000000  
        $display("TIMEOUT");
        $finish();
    end

endmodule