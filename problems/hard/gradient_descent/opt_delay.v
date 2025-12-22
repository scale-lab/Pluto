// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter DATA_WIDTH = 16,            
    parameter LR_WIDTH = 8,    
    parameter FRAC_BITS = 8    
)(
    input  wire                         clk,
    input  wire                         rst,
    input  wire                         enable,    
    
    input  wire signed [DATA_WIDTH-1:0] gradient,  
    input  wire        [LR_WIDTH-1:0]   learning_rate,
    input  wire signed [DATA_WIDTH-1:0] current_weight, 
    
    output reg  signed [DATA_WIDTH-1:0] updated_weight  
);

    localparam MULT_WIDTH = DATA_WIDTH + LR_WIDTH;
    
    reg signed [MULT_WIDTH-1:0] lr_times_grad_r;
    reg signed [DATA_WIDTH-1:0] current_weight_r;
    reg                         enable_r;

    always @(posedge clk) begin
        if (rst) begin
            lr_times_grad_r <= '0;
            current_weight_r <= '0;
            enable_r <= 1'b0;
        end else begin
            lr_times_grad_r <= gradient * learning_rate;   
            current_weight_r <= current_weight;
            enable_r <= enable;
        end
    end
    
    reg signed [DATA_WIDTH-1:0] scaled_update_r;
    reg signed [DATA_WIDTH-1:0] current_weight_r2;
    reg                         enable_r2;

    always @(posedge clk) begin
        if (rst) begin
            scaled_update_r <= '0;
            current_weight_r2 <= '0;
            enable_r2 <= 1'b0;
        end else begin
            scaled_update_r <= lr_times_grad_r >>> FRAC_BITS; 
            current_weight_r2 <= current_weight_r;
            enable_r2 <= enable_r;
        end
    end
    
    always @(posedge clk) begin
        if (rst) begin
            updated_weight <= '0;
        end else if (enable_r2) begin 
            updated_weight <= current_weight_r2 - scaled_update_r;   
        end 
    end

endmodule