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
  assign out = in >> ctrl;   
endmodule
