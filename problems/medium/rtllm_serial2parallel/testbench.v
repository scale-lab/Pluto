// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
`timescale 1 ps/1 ps

module stimulus_gen #(parameter WIDTH=8) (
    input  wire              clk,
    input  wire              load_new,  
    output reg  [WIDTH-1:0]  x
);
    initial x = {WIDTH{1'b0}};
    always @(posedge clk) begin
        if (load_new) x <= $random;
    end
endmodule

module tb();

    reg clk = 0;
    initial forever #5 clk = ~clk; 

    reg rst_n = 0;
    initial begin
        repeat (3) @(posedge clk);
        rst_n = 1;
    end

    localparam WIDTH           = 8;
    localparam OUT_WIDTH       = 8;
    localparam MAX_WAIT_CYCLES = 50;    
    localparam TOTAL_VECTORS   = 200;  

    wire [WIDTH-1:0]  x_rand;
    reg               load_new = 0;

    reg               din_serial = 0;
    reg               din_valid  = 0;

    wire [OUT_WIDTH-1:0] out_opt, out_unopt;
    wire                 vld_opt, vld_unopt;

    integer errors = 0;
    integer test_vector = 0;
    integer wait_cycles = 0;
    integer total_cycles = 0;

    localparam IDLE        = 2'b00;
    localparam LOAD_VECTOR = 2'b01;
    localparam WAIT_MATCH  = 2'b10;
    localparam VECTOR_DONE = 2'b11;

    reg [1:0] state = IDLE, next_state;

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(1, clk, rst_n, din_serial, din_valid,
                     out_opt, out_unopt, vld_opt, vld_unopt,
                     state, test_vector, wait_cycles);
    end

    stimulus_gen #(WIDTH) stim (
        .clk      (clk),
        .load_new (load_new),
        .x        (x_rand)
    );

    opt_model opt (
        .clk          (clk),
        .rst_n        (rst_n),
        .din_serial   (din_serial),
        .din_valid    (din_valid),
        .dout_parallel(out_opt),
        .dout_valid   (vld_opt)
    );

    unopt_model unopt (
        .clk          (clk),
        .rst_n        (rst_n),
        .din_serial   (din_serial),
        .din_valid    (din_valid),
        .dout_parallel(out_unopt),
        .dout_valid   (vld_unopt)
    );


    reg [WIDTH-1:0] payload  = {WIDTH{1'b0}};
    reg [3:0]       bit_idx  = 0;       
    reg             injecting = 0;       

    reg prev_vld_opt   = 1'b0, prev_vld_unopt = 1'b0;
    reg hit_opt        = 1'b0, hit_unopt      = 1'b0;
    reg [OUT_WIDTH-1:0] cap_opt, cap_unopt;

    wire tb_match = hit_opt & hit_unopt & (cap_opt === cap_unopt);

    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (rst_n && test_vector < TOTAL_VECTORS)
                    next_state = LOAD_VECTOR;
            end
            LOAD_VECTOR: begin
                next_state = WAIT_MATCH;
            end
            WAIT_MATCH: begin
                if (tb_match)
                    next_state = VECTOR_DONE;
                else if (wait_cycles >= MAX_WAIT_CYCLES)
                    next_state = VECTOR_DONE; 
            end
            VECTOR_DONE: begin
                if (test_vector < TOTAL_VECTORS)
                    next_state = LOAD_VECTOR;
                else
                    next_state = IDLE;
            end
        endcase
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            state        <= IDLE;
            test_vector  <= 0;
            wait_cycles  <= 0;
            errors       <= 0;
            load_new     <= 0;
            total_cycles <= 0;

            injecting    <= 0;
            bit_idx      <= 0;
            din_valid    <= 0;
            din_serial   <= 0;

            payload      <= 0;

            prev_vld_opt   <= 1'b0;
            prev_vld_unopt <= 1'b0;
            hit_opt        <= 1'b0;
            hit_unopt      <= 1'b0;
            cap_opt        <= 0;
            cap_unopt      <= 0;
        end else begin
            state        <= next_state;
            total_cycles <= total_cycles + 1;

            if (vld_opt & ~prev_vld_opt) begin
                hit_opt <= 1'b1;
                cap_opt <= out_opt;
            end
            if (vld_unopt & ~prev_vld_unopt) begin
                hit_unopt <= 1'b1;
                cap_unopt <= out_unopt;
            end
            prev_vld_opt   <= vld_opt;
            prev_vld_unopt <= vld_unopt;

            case (state)
                IDLE: begin
                    wait_cycles <= 0;
                    load_new    <= 0;
                    injecting   <= 0;
                    din_valid   <= 0;
                end

                LOAD_VECTOR: begin
                    load_new     <= 1'b1;
                    payload      <= x_rand;   
                    injecting    <= 1'b1;
                    bit_idx      <= 0;        
                    din_valid    <= 1'b1;
                    din_serial   <= x_rand[0];

                    hit_opt      <= 1'b0;
                    hit_unopt    <= 1'b0;

                    wait_cycles  <= 0;
                    test_vector  <= test_vector + 1;

                    $display("Time=%0t | Loading vector %0d | payload=0x%02h (serializing 8 bits)",
                             $time, test_vector + 1, x_rand);
                end

                WAIT_MATCH: begin
                    load_new    <= 1'b0;
                    wait_cycles <= wait_cycles + 1;

                    if (injecting) begin
                        if (bit_idx == 7) begin
                            injecting  <= 1'b0;
                            din_valid  <= 1'b0;
                        end else begin
                            bit_idx    <= bit_idx + 1;
                            din_serial <= payload[bit_idx + 1];
                            din_valid  <= 1'b1;
                        end
                    end else begin
                        din_valid <= 1'b0;
                    end

                    $display("Time=%0t | Vec=%0d | din_valid=%0b din_serial=%0b | vld_opt=%0b vld_unopt=%0b | hits(opt,unpt)=(%0b,%0b) | wait=%0d%s",
                             $time, test_vector, din_valid, din_serial,
                             vld_opt, vld_unopt, hit_opt, hit_unopt, wait_cycles,
                             tb_match ? " | MATCH" :
                             (wait_cycles>=MAX_WAIT_CYCLES ? " | TIMEOUT" : ""));

                    if (!tb_match && wait_cycles >= MAX_WAIT_CYCLES) begin
                        errors <= errors + 1;
                        $display("TIMEOUT @ vec %0d: opt_out=0x%02h unopt_out=0x%02h (captured when each valid rose)", 
                                 test_vector, cap_opt, cap_unopt);
                    end
                end

                VECTOR_DONE: begin
                    din_valid <= 1'b0;
                end
            endcase

            if (state == VECTOR_DONE && test_vector >= TOTAL_VECTORS) begin
                $display("=====================================");
                $display("Simulation completed.");
                $display("Total test vectors: %0d", TOTAL_VECTORS);
			    $display("Total mismatches: %1d out of %1d samples", errors, TOTAL_VECTORS);
                $display("Failed vectors (no equal captured outputs within %0d cycles): %0d",
                         MAX_WAIT_CYCLES, errors);
                $display("Success rate: %0.1f%%", (TOTAL_VECTORS - errors) * 100.0 / TOTAL_VECTORS);
                $display("Total simulation cycles: %0d", total_cycles);
                $display("Simulation finished at %0d ps", $time);
                $display("=====================================");
                $finish;
            end
        end
    end

    initial begin
      #10000000
        $display("GLOBAL TIMEOUT - Simulation took too long");
        $display("Completed %0d out of %0d vectors", test_vector, TOTAL_VECTORS);
        $display("Failed vectors: %0d", errors);
        $finish();
    end

    final begin
        $display("Simulation completed.");
        $display("Total mismatches: %0d out of %0d samples", errors, clocks);
        $display("Simulation finished at %0d ps", $time);
    end
    
endmodule
