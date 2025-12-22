// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  [7:0] in,
    input  [2:0] shift,
    output [7:0] out
);
    wire [7:0] s1, s2, s3;

    assign s1 = shift[0] ? {in[6:0], in[7]}       : in;
    assign s2 = shift[1] ? {s1[5:0], s1[7:6]}     : s1;
    assign s3 = shift[2] ? {s2[3:0], s2[7:4]}     : s2;

    assign out = s3;
endmodule
