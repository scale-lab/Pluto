// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input clk, rst,
    input [7:0] x0, x1, x2, x3,
    output reg [7:0] max_value
);

    reg [7:0] stage1_result;
    
    always @(posedge clk ) begin
        if (rst)
            stage1_result <= 8'd0;
        else
            stage1_result <= ((x0 > x1) ? x0 : x1) > ((x2 > x3) ? x2 : x3) ? 
                              ((x0 > x1) ? x0 : x1) : 
                              ((x2 > x3) ? x2 : x3);
    end

    always @(posedge clk ) begin
        if (rst)
            max_value <= 8'd0;
        else
            max_value <= stage1_result;
    end

endmodule
