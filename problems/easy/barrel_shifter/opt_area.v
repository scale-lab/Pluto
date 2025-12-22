// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire [7:0] in,
  input  wire [2:0] ctrl,  
  output wire [7:0] out
);
  wire [7:0] shift_4;
  wire [7:0] shift_2;
  wire [7:0] shift_1;

  assign shift_4 = ctrl[2] ? (in >> 4) : in;
  assign shift_2 = ctrl[1] ? (shift_4 >> 2) : shift_4;
  assign shift_1 = ctrl[0] ? (shift_2 >> 1) : shift_2;

  assign out = shift_1;     
endmodule
