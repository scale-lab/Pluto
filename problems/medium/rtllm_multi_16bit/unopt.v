// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// Portions derived from RTLLM, Copyright (c) 2024 Nora Lu
//
// This file contains code under multiple licenses:
// - BSD-style license (see LICENSE file)
// - MIT License for RTLLM-derived portions (see LICENSE file)
module unopt_model(
    input clk,
    input rst_n,      
    input start,      
    input [15:0] ain,  
    input [15:0] bin,  
    output [31:0] yout,
    output done
);

    reg [15:0] areg;      
    reg [15:0] breg; 
    reg [31:0] yout_r;    
    reg        done_r;
    reg [4:0]  i;      

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            i <= 5'd0;
        end else if (!start) begin
            i <= 5'd0;                 
        end else if (i < 5'd17) begin
            i <= i + 1'b1;             
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            done_r <= 1'b0;
        end else if (i == 5'd16) begin
            done_r <= 1'b1;
        end else if (i == 5'd17) begin
            done_r <= 1'b0;
        end
    end
    assign done = done_r;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            areg   <= 16'h0000;
            breg   <= 16'h0000;
            yout_r <= 32'h0000_0000;
        end else if (start) begin
            if (i == 5'd0) begin
                areg   <= ain;
                breg   <= bin;
                yout_r <= 32'h0000_0000;
            end else if (i > 5'd0 && i < 5'd17) begin
                if (breg[i-1]) begin
                    yout_r <= yout_r + ({16'h0000, areg} << (i-1));
                end
            end
        end
    end

    assign yout = yout_r;

endmodule
