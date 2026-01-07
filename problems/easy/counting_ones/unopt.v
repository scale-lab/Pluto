// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model #(parameter
  DATA_WIDTH = 16
) (
  input [DATA_WIDTH-1:0] din,
  output logic [$clog2(DATA_WIDTH):0] dout
);

    integer i; 
    logic [$clog2(DATA_WIDTH):0] temp_dout; 

    always_comb begin
        temp_dout = 0; 
        for (i = 0; i < DATA_WIDTH; i = i + 1) begin
            if (din[i] == 1'b1) begin
                temp_dout = temp_dout + 1; 
            end else begin
                temp_dout = temp_dout + 0; 
            end
        end
        dout = temp_dout; 
    end
endmodule