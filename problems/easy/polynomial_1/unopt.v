// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input signed [7:0] in_0,
    output signed [15:0] out
);
    wire signed [8:0] x_plus_1 = in_0 + 1; 
    assign out = x_plus_1 * x_plus_1;
endmodule
