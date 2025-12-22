// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input [2:0] sel,
  input [3:0] data0,
  input [3:0] data1,
  input [3:0] data2,
  input [3:0] data3,
  input [3:0] data4,
  input [3:0] data5,
  output [3:0] out
);

  assign out = (sel == 3'h0) ? data0 :
              (sel == 3'h1) ? data1 :
              (sel == 3'h2) ? data2 :
              (sel == 3'h3) ? data3 :
              (sel == 3'h4) ? data4 :
              (sel == 3'h5) ? data5 : 4'b0;

endmodule