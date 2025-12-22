// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  wire        clk,     
    input  wire        rst_n,   
    input  wire        start,   
    input  wire [15:0] ain, 
    input  wire [15:0] bin,  
    output wire [31:0] yout, 
    output wire        done    
);

    reg [4:0] i;      
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)                   i <= 5'd0;
        else if (start && i < 5'd17)  i <= i + 5'd1;
        else if (!start)              i <= 5'd0;
    end

    reg done_r;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)        done_r <= 1'b0;
        else if (i==5'd16) done_r <= 1'b1;
        else if (i==5'd17) done_r <= 1'b0;
    end
    assign done = done_r;

    reg  [15:0] areg_shft;    
    reg  [31:0] bshift;         
    reg  [31:0] yout_r;      

    assign yout = yout_r;

    wire        sel     = areg_shft[0];
    wire [31:0] addend  = sel ? bshift : 32'b0;
    wire [31:0] sum_next = yout_r + addend;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            areg_shft <= 16'd0;
            bshift    <= 32'd0;
            yout_r    <= 32'd0;
        end else if (start) begin
            if (i == 5'd0) begin

                areg_shft <= ain;       
                bshift    <= {16'b0, bin};   
                yout_r    <= 32'd0;           
            end else if (i <= 5'd16) begin
                if (sel) yout_r <= sum_next;  
                areg_shft <= areg_shft >> 1;
                bshift    <= bshift    << 1;
            end
        end
    end

endmodule
