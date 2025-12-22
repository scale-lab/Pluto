// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input [7:0] a, b,
    output reg greater
);
    always @(*) begin
        if (a[7] > b[7])
            greater = 1;
        else if (a[7] < b[7])
            greater = 0;
        else if (a[6] > b[6])
            greater = 1;
        else if (a[6] < b[6])
            greater = 0;
        else if (a[5] > b[5])
            greater = 1;
        else if (a[5] < b[5])
            greater = 0;
        else if (a[4] > b[4])
            greater = 1;
        else if (a[4] < b[4])
            greater = 0;
        else if (a[3] > b[3])
            greater = 1;
        else if (a[3] < b[3])
            greater = 0;
        else if (a[2] > b[2])
            greater = 1;
        else if (a[2] < b[2])
            greater = 0;
        else if (a[1] > b[1])
            greater = 1;
        else if (a[1] < b[1])
            greater = 0;
        else if (a[0] > b[0])
            greater = 1;
        else
            greater = 0;
    end
endmodule