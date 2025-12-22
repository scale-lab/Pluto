// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  signed [7:0]  in_0,
    output signed [15:0] out
);
    wire signed [8:0] y = in_0 + 9'sd1;

    wire signed [17:0] y2_full = y * y;

    wire [15:0] y2_16 = {1'b0, y2_full[14:0]};

    assign out = y2_16;  
endmodule
