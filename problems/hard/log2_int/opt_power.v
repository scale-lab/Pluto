// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  signed [15:0] in_0,
    output signed [7:0]  out
);
    wire [15:0] abs_val = in_0[15] ? -in_0 : in_0;

    assign out = (in_0 <= 0) ? 8'd0 :
                 abs_val[15] ? 8'd15 :
                 abs_val[14] ? 8'd14 :
                 abs_val[13] ? 8'd13 :
                 abs_val[12] ? 8'd12 :
                 abs_val[11] ? 8'd11 :
                 abs_val[10] ? 8'd10 :
                 abs_val[9]  ? 8'd9  :
                 abs_val[8]  ? 8'd8  :
                 abs_val[7]  ? 8'd7  :
                 abs_val[6]  ? 8'd6  :
                 abs_val[5]  ? 8'd5  :
                 abs_val[4]  ? 8'd4  :
                 abs_val[3]  ? 8'd3  :
                 abs_val[2]  ? 8'd2  :
                 abs_val[1]  ? 8'd1  :
                 abs_val[0]  ? 8'd0  :
                 8'd0;
endmodule

