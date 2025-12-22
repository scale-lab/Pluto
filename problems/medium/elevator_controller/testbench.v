// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1ns/1ps

module stimulus_gen (
    input clk,
    input reset,
    output reg up_request,
    output reg down_request
);

    initial begin
        up_request = 0;
        down_request = 0;
    end

    // Generate random stimulus after the non-random test cases
    reg random_mode = 0;
    
    // Non-random test sequence
    reg [1:0] test_phase = 0;
    integer phase_counter = 0;
    
    always @(posedge clk) begin
        if (reset) begin
            up_request <= 0;
            down_request <= 0;
            test_phase <= 0;
            phase_counter <= 0;
            random_mode <= 0;
        end
        else begin
            if (!random_mode) begin
                // Non-random test cases
                case (test_phase)
                    0: begin // No request phase
                        up_request <= 0;
                        down_request <= 0;
                        if (phase_counter >= 3) begin
                            test_phase <= 1;
                            phase_counter <= 0;
                        end else begin
                            phase_counter <= phase_counter + 1;
                        end
                    end
                    
                    1: begin // Up request phase
                        up_request <= 1;
                        down_request <= 0;
                        if (phase_counter >= 3) begin
                            test_phase <= 2;
                            phase_counter <= 0;
                        end else begin
                            phase_counter <= phase_counter + 1;
                        end
                    end
                    
                    2: begin // Down request phase
                        up_request <= 0;
                        down_request <= 1;
                        if (phase_counter >= 3) begin
                            test_phase <= 3;
                            phase_counter <= 0;
                        end else begin
                            phase_counter <= phase_counter + 1;
                        end
                    end
                    
                    3: begin // Both requests phase
                        up_request <= 1;
                        down_request <= 1;
                        if (phase_counter >= 3) begin
                            random_mode <= 1; // Switch to random mode
                            phase_counter <= 0;
                        end else begin
                            phase_counter <= phase_counter + 1;
                        end
                    end
                endcase
            end
            else begin
                // Random test generation after non-random tests
                up_request <= $random % 2;
                down_request <= $random % 2;
            end
        end
    end

endmodule

module tb();
    reg clk = 0;
    reg reset = 1;
    initial forever #5 clk = ~clk; 
    
    wire up_request, down_request;
    
    wire [1:0] state_opt, state_unopt;
    
    integer errors = 0;
    integer errortime = 0;
    integer clocks = 0;
    integer total_cycles = 100;
    
    initial begin 
        $dumpfile("elevator_wave.vcd");
        $dumpvars(1, clk, reset, up_request, down_request, state_opt, state_unopt);
    end
    
    wire tb_match;
    assign tb_match = (state_opt === state_unopt);
    
    stimulus_gen stim1 (
        .clk(clk),
        .reset(reset),
        .up_request(up_request),
        .down_request(down_request)
    );
    
    opt_model opt_model (
        .clk(clk),
        .reset(reset),
        .up_request(up_request),
        .down_request(down_request),
        .state(state_opt)
    );
    
    unopt_model unopt_model (
        .clk(clk),
        .reset(reset),
        .up_request(up_request),
        .down_request(down_request),
        .state(state_unopt)
    );
    
    initial begin
        reset = 1;
        #20 reset = 0; 
    end
    
    parameter IDLE = 2'b00;
    parameter MOVING_UP = 2'b01;
    parameter MOVING_DOWN = 2'b10;
    
    always @(posedge clk) begin
        clocks = clocks + 1;
        
        if (!tb_match) begin
            if (errors == 0) errortime = $time;
            errors = errors + 1;
        end
        
        $display("Time=%0t | Cycle=%0d | reset=%b | up_req=%b | down_req=%b | opt_state=%b | unopt_state=%b | match=%b",
            $time, clocks, reset, up_request, down_request,
            state_opt, state_unopt, tb_match);
        
        case(state_opt)
            IDLE: $display("  OPT State: IDLE");
            MOVING_UP: $display("  OPT State: MOVING_UP");
            MOVING_DOWN: $display("  OPT State: MOVING_DOWN");
            default: $display("  OPT State: UNKNOWN");
        endcase
        
        case(state_unopt)
            IDLE: $display("  UNOPT State: IDLE");
            MOVING_UP: $display("  UNOPT State: MOVING_UP");
            MOVING_DOWN: $display("  UNOPT State: MOVING_DOWN");
            default: $display("  UNOPT State: UNKNOWN");
        endcase
        
        if (clocks >= total_cycles) begin
            $display("==================================================");
            $display("Simulation completed.");
            $display("Total mismatches: %1d out of %1d samples", errors, clocks);
            if (errors > 0) $display("First mismatch occurred at time %0t", errortime);
            $display("Simulation finished at %0d ns", $time);
            $display("==================================================");
            $finish;
        end
    end
    
    initial begin
      #100000
        $display("TIMEOUT");
        $finish();
    end

endmodule