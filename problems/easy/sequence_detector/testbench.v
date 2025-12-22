// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen (
    input clk,
    input resetn,
    output reg din
);
    reg [3:0] counter;
    
    initial begin
        counter = 0;
        din = 0;
    end
    
    always @(posedge clk) begin
        if (!resetn) begin
            counter <= 0;
            din <= 0;
        end else begin
            counter <= counter + 1;
            
            case (counter)
                4'd3: din <= 1;
                4'd4: din <= 0;
                4'd5: din <= 1;
                4'd6: din <= 0; 
                default: din <= $random & 1; 
            endcase
        end
    end
endmodule


module tb();
    reg clk = 0;
    reg resetn = 0;
    wire din;

    initial forever #5 clk = ~clk;
    initial begin
        #10 resetn = 1;
    end

    wire dout_opt, dout_unopt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 200;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, dout_opt, dout_unopt);
    end

    wire tb_match;
    assign tb_match = (dout_opt === dout_unopt);

    stimulus_gen stimulus (
        .clk(clk),
        .resetn(resetn),
        .din(din)
    );

    opt_model opt_model (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .dout(dout_opt)
    );

    unopt_model unopt_model (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .dout(dout_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;
        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end

        $display("Time=%0t | Cycle=%0d | resetn=%b | din=%b | opt=%b | unopt=%b | match=%b",
                 $time, clocks, resetn, din, dout_opt, dout_unopt, tb_match);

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