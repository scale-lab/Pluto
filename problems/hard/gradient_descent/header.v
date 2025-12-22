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