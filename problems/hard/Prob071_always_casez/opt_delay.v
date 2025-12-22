// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input [7:0] in,
    output [2:0] pos
);

    wire L_has1 = |in[3:0];
    wire H_has1 = |in[7:4];
    
    wire L_lower_has1 = in[0] | in[1];
    wire L_upper_has1 = in[2] | in[3];
    wire [1:0] L_enc;
    assign L_enc[1] = L_upper_has1 & ~L_lower_has1;
    assign L_enc[0] = (in[1] & ~in[0]) | (in[3] & ~in[2] & ~L_lower_has1);
    
    wire H_lower_has1 = in[4] | in[5];
    wire H_upper_has1 = in[6] | in[7];
    wire [1:0] H_enc;
    assign H_enc[1] = H_upper_has1 & ~H_lower_has1;
    assign H_enc[0] = (in[5] & ~in[4]) | (in[7] & ~in[6] & ~H_lower_has1);
    
    assign pos[2] = H_has1 & ~L_has1;
    assign pos[1:0] = L_has1 ? L_enc : H_enc;

endmodule