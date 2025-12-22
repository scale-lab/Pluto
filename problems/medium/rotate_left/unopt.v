// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
  input  logic [7:0] in,
  input  logic [2:0] shift,
  output logic [7:0] out
);
  wire [7:0] r1 = {in[6:0], in[7]};
  wire [7:0] r2 = {in[5:0], in[7:6]};
  wire [7:0] r3 = {in[4:0], in[7:5]};
  wire [7:0] r4 = {in[3:0], in[7:4]};
  wire [7:0] r5 = {in[2:0], in[7:3]};
  wire [7:0] r6 = {in[1:0], in[7:2]};
  wire [7:0] r7 = {in[0],   in[7:1]};

  always_comb begin
    out = (shift==3'd7) ? r7 :
          (shift==3'd6) ? r6 :
          (shift==3'd5) ? r5 :
          (shift==3'd4) ? r4 :
          (shift==3'd3) ? r3 :
          (shift==3'd2) ? r2 :
          (shift==3'd1) ? r1 :
                           in;   
  end
endmodule

