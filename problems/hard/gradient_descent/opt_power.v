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
    
    wire signed [DATA_WIDTH-1:0] gated_gradient = enable ? gradient : '0;
    wire [LR_WIDTH-1:0] gated_learning_rate = enable ? learning_rate : '0;
    
    wire signed [MULT_WIDTH-1:0] lr_times_grad = enable ? (gated_gradient * gated_learning_rate) : '0;
    
    wire signed [DATA_WIDTH-1:0] scaled_update = lr_times_grad >>> FRAC_BITS;
    
    wire signed [DATA_WIDTH-1:0] new_weight = current_weight - scaled_update;
    
    always @(posedge clk) begin
        if (rst)
            updated_weight <= '0;
        else if (enable)
            updated_weight <= new_weight;
    end

endmodule

