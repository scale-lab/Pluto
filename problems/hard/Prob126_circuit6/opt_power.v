// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input [2:0] a,
    output [15:0] q
);

    assign q = (a == 3'd0) ? 16'h1232 :
               (a == 3'd1) ? 16'haee0 :
               (a == 3'd2) ? 16'h27d4 :
               (a == 3'd3) ? 16'h5a0e :
               (a == 3'd4) ? 16'h2066 :
               (a == 3'd5) ? 16'h64ce :
               (a == 3'd6) ? 16'hc526 :
                              16'h2f19; 

endmodule