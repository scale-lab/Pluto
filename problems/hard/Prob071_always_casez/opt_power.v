// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input [7:0] in,
  output [2:0] pos
);

  wire [1:0] sel_upper, sel_lower;
  wire       upper_valid, lower_valid;

  assign {lower_valid, sel_lower} = 
    (in[0]) ? {1'b1, 2'd0} :
    (in[1]) ? {1'b1, 2'd1} :
    (in[2]) ? {1'b1, 2'd2} :
    (in[3]) ? {1'b1, 2'd3} : {1'b0, 2'd0};

  assign {upper_valid, sel_upper} = 
    (in[4]) ? {1'b1, 2'd0} :
    (in[5]) ? {1'b1, 2'd1} :
    (in[6]) ? {1'b1, 2'd2} :
    (in[7]) ? {1'b1, 2'd3} : {1'b0, 2'd0};

  assign pos = lower_valid ? {1'b0, sel_lower} : 
               upper_valid ? {1'b1, sel_upper} : 3'b0;

endmodule