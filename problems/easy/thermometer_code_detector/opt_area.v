// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter
    DATA_WIDTH = 8
) (
    input [DATA_WIDTH-1:0] codeIn,
    output isThermometer
);
    wire [DATA_WIDTH-2:0] transitions;
    
    genvar i;
    generate
        for (i = 0; i < DATA_WIDTH-1; i = i + 1) begin : gen_transitions
            assign transitions[i] = codeIn[i] ^ codeIn[i+1];
        end
    endgenerate
    
 
    wire has_transition = (transitions != 0);
    wire at_most_one_transition = (transitions & (transitions - 1)) == 0;
    
    assign isThermometer = has_transition & at_most_one_transition;

endmodule

