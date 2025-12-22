// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model(
    input wire [15:0] A,
    input wire [7:0] B,
    output wire [15:0] result,
    output wire [15:0] odd
);

wire [8:0] sub_results[0:15];
wire [8:0] shifted_remainders[0:15];
wire [7:0] remainder[0:16];
wire [15:0] quotient;

assign remainder[0] = 8'b0;

genvar j;
generate
    for (j = 0; j < 16; j = j + 1) begin : div_stage
        assign shifted_remainders[j] = {remainder[j], A[15-j]};
        
        assign sub_results[j] = shifted_remainders[j] - {1'b0, B};
        
        assign quotient[15-j] = ~sub_results[j][8];
        
        assign remainder[j+1] = quotient[15-j] ? sub_results[j][7:0] : shifted_remainders[j][7:0];
    end
endgenerate

assign result = quotient;
assign odd = {8'b0, remainder[16]};

endmodule


