// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter
    DATA_WIDTH = 32 
)(
    input [DATA_WIDTH-1:0] a,     
    input [DATA_WIDTH-1:0] b,      
    output [DATA_WIDTH-1:0] sum,  
    output cout                    
);

    assign {cout, sum} = a + b;

endmodule
