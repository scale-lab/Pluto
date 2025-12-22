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