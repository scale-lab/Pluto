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
  input [DATA_WIDTH-1:0] gray,
  output logic [DATA_WIDTH-1:0] bin
);

    int i;
    logic [DATA_WIDTH-1:0] temp;

    always @(*) begin
        for(i=0; i<DATA_WIDTH; i++) begin
            temp[i] = ^(gray >> i);
        end
    end

    assign bin = temp;

endmodule