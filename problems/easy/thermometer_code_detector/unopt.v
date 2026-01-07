// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model #(parameter
    DATA_WIDTH = 8
) (
    input [DATA_WIDTH-1:0] codeIn,
    output reg isThermometer
);

    reg [$clog2(DATA_WIDTH)-1:0] n_toggle_state;
    reg [$clog2(DATA_WIDTH)-1:0] n_toggle;

    always_comb begin

        n_toggle_state = 0;
        n_toggle = 0;

        for (int i = 1; i < DATA_WIDTH; i++) begin
            n_toggle_state = n_toggle_state + (codeIn[i - 1] ^ codeIn[i]); 
        end

        if (n_toggle_state == 1) begin
            n_toggle = 1;
        end else begin
            n_toggle = 0;
        end

    end 

    assign isThermometer = (n_toggle_state == 1) ? 1'b1 : 1'b0;

endmodule