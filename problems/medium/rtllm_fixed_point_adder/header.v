// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter Q = 15,                
  parameter N = 32               
)(
  input  wire [N-1:0] a,       
  input  wire [N-1:0] b,    
  output wire [N-1:0] c 
);