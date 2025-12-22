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
    wire [DATA_WIDTH-2:0] transitions = codeIn[DATA_WIDTH-2:0] ^ codeIn[DATA_WIDTH-1:1];
    
    wire has_transition = |transitions;
    
    wire at_most_one_bit = (transitions & (transitions - 1)) == 0;
    
    assign isThermometer = has_transition & at_most_one_bit;

endmodule