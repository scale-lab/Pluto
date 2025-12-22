// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  [7:0] in,
    input  [2:0] shift,
    output reg [7:0] out
);
    always @(*) begin
        case (shift)
            3'd0: out = in;
            3'd1: out = {in[6:0], in[7]};
            3'd2: out = {in[5:0], in[7:6]};
            3'd3: out = {in[4:0], in[7:5]};
            3'd4: out = {in[3:0], in[7:4]};
            3'd5: out = {in[2:0], in[7:3]};
            3'd6: out = {in[1:0], in[7:2]};
            3'd7: out = {in[0],   in[7:1]};
            default: out = in;
        endcase
    end
endmodule

