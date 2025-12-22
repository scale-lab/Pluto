// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps 

module stimulus_gen (
    input  clk,
    output reg [7:0] din,
    output reg       wr,
    output reg resetn
);
    integer test_phase = 0;
    integer cycle_count = 0;
    
    initial begin
        din = 8'b0;
        wr  = 1'b0;
        resetn = 1'b0;
        #25 resetn = 1; 
    end

    always @(posedge clk) begin
        if (resetn) begin
            cycle_count <= cycle_count + 1;
            din <= $random;
            
            case (test_phase)
                0: begin
                    wr <= (cycle_count <= 10) ? 1'b1 : 1'b0;
                    if (cycle_count == 15) test_phase <= 1;
                end
                
                1: begin
                    wr <= (cycle_count <= 25) ? 1'b1 : 1'b0;
                    if (cycle_count == 30) test_phase <= 2;
                end
                
                2: begin
                    wr <= 1'b0;
                    if (cycle_count == 45) test_phase <= 3;
                end
                
                3: begin
                    wr <= ($random % 4) == 0; 
                    if (cycle_count == 105) test_phase <= 4;
                end
                
                4: begin
                    wr <= (cycle_count <= 120) ? 1'b1 : 1'b0;
                    if (cycle_count == 125) test_phase <= 5;
                end
                
                default: begin
                    wr <= $random % 2; 
                end
            endcase
        end
        else begin
            cycle_count <= 0;
            test_phase <= 0;
        end
    end
endmodule

module tb();

    reg clk = 0;
    always #5 clk = ~clk; 

    wire resetn;
   
    wire [7:0] din;
    wire       wr;

    wire [7:0] dout_opt, dout_unopt;
    wire       full_opt, empty_opt;
    wire       full_unopt, empty_unopt;

    integer errors       = 0;
    integer errortime    = 0;
    integer clocks       = 0;
    integer total_cycles = 200;
    
    integer writes_attempted = 0;
    integer writes_to_full = 0;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(0, tb); 
    end

    wire tb_match = (dout_opt  === dout_unopt) &&
                    (full_opt  === full_unopt) &&
                    (empty_opt === empty_unopt);

    stimulus_gen stim (
        .clk (clk),
        .din (din),
        .wr  (wr),
        .resetn (resetn)
    );

    opt_model opt_fifo (
        .clk   (clk),
        .resetn(resetn),
        .din   (din),
        .wr    (wr),
        .dout  (dout_opt),
        .full  (full_opt),
        .empty (empty_opt)
    );

    unopt_model unopt_fifo (
        .clk   (clk),
        .resetn(resetn),
        .din   (din),
        .wr    (wr),
        .dout  (dout_unopt),
        .full  (full_unopt),
        .empty (empty_unopt)
    );

    always @(posedge clk) begin
        clocks = clocks + 1;
        
        if (resetn && wr) begin
            writes_attempted = writes_attempted + 1;
            if (full_opt) writes_to_full = writes_to_full + 1;
        end
        
        #1; 
        
        $display("Time=%0t | Cycle=%0d | resetn=%b | din=%h wr=%b | opt_out=%h full=%b empty=%b | unopt_out=%h full=%b empty=%b | match=%b",
                 $time, clocks, resetn, din, wr,
                 dout_opt, full_opt, empty_opt,
                 dout_unopt, full_unopt, empty_unopt,
                 tb_match);

        if (!tb_match) begin
            if (errors == 0) begin
                errortime = $time;
                $display("*** FIRST MISMATCH at cycle %0d, time %0t ***", clocks, $time);
            end
            errors = errors + 1;
        end

        if (resetn) begin
            if (empty_opt && full_opt) begin
                $display("ERROR: OPT FIFO shows both empty and full at cycle %0d", clocks);
            end
            if (empty_unopt && full_unopt) begin
                $display("ERROR: UNOPT FIFO shows both empty and full at cycle %0d", clocks);
            end
            
            if (empty_opt && (dout_opt !== 8'h00)) begin
                $display("ERROR: OPT FIFO output non-zero (%02h) when empty at cycle %0d", dout_opt, clocks);
            end
        end

        if (clocks >= total_cycles) begin
            $display("Simulation completed.");
            $display("Total mismatches: %1d out of %1d samples", errors, clocks);
            $display("Simulation finished at %0d ps", $time);
            $finish;
        end
    end

    initial begin
        #10000; 
        $display("TIMEOUT - Test did not complete in expected time");
        $finish;
    end

endmodule