// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
 input a, b, c,
 output out
);
  assign out = (a & b) ? 1'b1 : 
               (b & c) ? 1'b1 :
               (a & c) ? 1'b1 : 1'b0;
endmodule