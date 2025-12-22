// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps 

module tb();
    reg clk = 0;
    initial forever #5 clk = ~clk; 

    reg resetn = 0;
    initial begin
        resetn = 0;
        #15 resetn = 1;  
        #100 resetn = 0; 
        #10 resetn = 1;  
        #150 resetn = 0;
        #10 resetn = 1;  
    end

    reg [4:0] init = 0;
    reg din = 0;
    wire seen_ref, seen_delay_opt;

    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 300;

    integer test_case = 0;
    reg [31:0] din_sequence = 32'b0; 
    reg test_mode = 0; 

    unopt_model ref_model (
        .clk(clk),
        .resetn(resetn),
        .init(init),
        .din(din),
        .seen(seen_ref)
    );

    opt_model dut_model (
        .clk(clk),
        .resetn(resetn),
        .init(init),
        .din(din),
        .seen(seen_delay_opt)
    );

    logic seen_ref_delayed;
    always_ff @(posedge clk) begin
        if(!resetn) begin
            seen_ref_delayed <= 1'b0;
        end else begin
            seen_ref_delayed <= seen_ref;
        end
    end

    wire tb_match;
    assign tb_match = (seen_delay_opt === seen_ref_delayed);
    
    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, resetn, init, din, seen_ref, seen_delay_opt, tb_match, seen_ref_delayed, test_case);
    end

    always @(posedge clk) begin
        din_sequence <= {din_sequence[30:0], din}; 

        if (clocks == 50) test_mode = 1;
        if (clocks == 150) test_mode = 0;
        if (clocks == 200) test_mode = 1;

        if (!resetn) begin
            test_case <= test_case + 1;
            case (test_case % 7)
                0: init <= 5'b10101; 
                1: init <= 5'b00001;
                2: init <= 5'b10000; 
                3: init <= 5'b11111; 
                4: init <= 5'b00000; 
                5: init <= 5'b01010; 
                6: init <= 5'b11000; 
            endcase
        end else if (test_mode) begin

            case (test_case % 7)
                0: begin 
                    if (clocks % 10 == 0) begin
                        din <= 1; 
                    end else if (clocks % 10 == 1) begin
                        din <= 0;
                    end else if (clocks % 10 == 2) begin
                        din <= 1;
                    end else if (clocks % 10 == 3) begin
                        din <= 0;
                    end else if (clocks % 10 == 4) begin
                        din <= 1; 
                    end else begin
                        din <= $random % 2; 
                    end
                end
                1: begin 
                    if (clocks % 8 == 0) begin
                        din <= 0; 
                    end else if (clocks % 8 == 1) begin
                        din <= 0;
                    end else if (clocks % 8 == 2) begin
                        din <= 0;
                    end else if (clocks % 8 == 3) begin
                        din <= 0;
                    end else if (clocks % 8 == 4) begin
                        din <= 1;
                    end else begin
                        din <= $random % 2;
                    end
                end
                2, 3, 4, 5, 6: begin
                    if (clocks % 12 < 5) begin
                        din <= init[4 - (clocks % 5)]; 
                    end else begin
                        din <= $random % 2; 
                    end
                end
            endcase
        end else begin
            din <= $random % 2;
            if (clocks % 20 == 0) begin
                init <= $random % 32; 
            end
        end

        clocks = clocks + 1;
        if (resetn) begin
            if (!tb_match) begin
                if (errors == 0) errortime = $time;
                errors = errors + 1;
                $display("Time=%0t|Cycle=%0d|resetn=%b|init=%b|din=%b|ref_seen=%b|opt_seen=%b|match=%b|last_bits=%b",
                    $time, clocks, resetn, init, din, seen_ref, seen_delay_opt, tb_match, din_sequence);
            end
        end

        if (clocks >= total_cycles) begin
            $display("\n=== Simulation Summary ===");
            if (errors > 0) begin
                $display("FAIL: Total mismatches: %1d out of %1d samples", errors, clocks);
                $display("First error occurred at time %0d ps", errortime);
            end else begin
                $display("PASS: No errors detected - pipelined design matches delayed reference!");
            end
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