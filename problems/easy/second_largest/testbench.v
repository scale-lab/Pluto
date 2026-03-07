// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns / 1ps

module stimulus_gen (
    input  clk,
    input  resetn,
    output reg [31:0] din
);
    integer phase;

    initial begin
        din   = 32'd0;
        phase = 0;
    end

    always @(posedge clk) begin
        if (!resetn) begin
            din   <= 32'd0;
            phase <= 0;
        end else begin
            case (phase)
                0:  begin din <= 32'd5; phase <= 1; end
                1:  begin din <= 32'd5; phase <= 2; end

                2:  begin din <= 32'd5; phase <= 3; end
                3:  begin din <= 32'd1; phase <= 4; end
                4:  begin din <= 32'd5; phase <= 5; end

                5:  begin din <= 32'd7; phase <= 6; end
                6:  begin din <= 32'd7; phase <= 7; end
                7:  begin din <= 32'd7; phase <= 8; end

                8:  begin din <= 32'd10; phase <= 9; end
                9:  begin din <= 32'd10; phase <= 10; end

                default: begin
                    din <= $random;
                    phase <= phase;
                end
            endcase
        end
    end
endmodule

module tb();
    reg clk = 0;
    reg resetn = 0;
    initial forever #5 clk = ~clk;
    
    wire [31:0] din;
    wire [31:0] dout_opt, dout_unopt;
    
    integer errors = 0;
    integer clocks = 0;
    integer total_cycles = 200;
    
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, din, dout_opt, dout_unopt);
    end
    
    wire tb_match = (dout_opt === dout_unopt);
    
    stimulus_gen stim (
        .clk(clk),
        .resetn(resetn),
        .din(din)
    );
    
    opt_model #(.DATA_WIDTH(32)) opt_model_inst (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .dout(dout_opt)
    );
    
    unopt_model #(.DATA_WIDTH(32)) unopt_model_inst (
        .clk(clk),
        .resetn(resetn),
        .din(din),
        .dout(dout_unopt)
    );
    
    initial begin
        resetn = 0;
        #20 resetn = 1;
    end
    
    always @(posedge clk) begin
        clocks = clocks + 1;
        
        if (!tb_match) begin
            errors = errors + 1;
        end
        
        $display("Time=%0t | Cycle=%0d | resetn=%b | din=%h | opt=%h | unopt=%h | match=%b",
                 $time, clocks, resetn, din, dout_opt, dout_unopt, tb_match);
    
        if (clocks >= total_cycles) begin
            $finish;
        end
    end
    
    initial begin
        #1000000;
        $display("TIMEOUT");
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end

endmodule