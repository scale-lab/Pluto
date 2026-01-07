// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input [7:0] din,
    output reg [255:0] dout
);

    parameter DIN_WIDTH = 8;

    reg [2**DIN_WIDTH-1:0] temp [2**DIN_WIDTH-1:0];

    genvar i;
    generate
        for (i = 0; i < 2**DIN_WIDTH; i++) begin
            assign temp[i] = (din == i) ? {{2**DIN_WIDTH-1-i{1'b0}}, {i+1{1'b1}}} : {2**DIN_WIDTH{1'b0}};
        end
    endgenerate

    assign dout = temp[din];

endmodule