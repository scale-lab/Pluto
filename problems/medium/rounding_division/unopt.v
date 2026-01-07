// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model #(parameter
  DIV_LOG2=3,
  OUT_WIDTH=32,
  IN_WIDTH=OUT_WIDTH+DIV_LOG2
) (
  input [IN_WIDTH-1:0] din,
  output logic [OUT_WIDTH-1:0] dout
);

    logic [OUT_WIDTH:0] temp;
    logic [OUT_WIDTH-1:0] truncated_din;

    assign truncated_din = din[IN_WIDTH-1:DIV_LOG2];
    assign temp = truncated_din + din[DIV_LOG2-1];

    always @(*) begin
        if (temp[OUT_WIDTH] == 1)
            dout = truncated_din;
        else
            dout = temp[OUT_WIDTH-1:0];
    end

endmodule