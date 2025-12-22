// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  wire      CLK,
    input  wire      RST,           
    output wire [5:0] Hours,       
    output reg  [5:0] Mins,
    output reg  [5:0] Secs
);