// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model #(parameter
  DATA_WIDTH = 32
) (
  input clk,
  input resetn,
  input [DATA_WIDTH-1:0] din,
  output logic [DATA_WIDTH-1:0] dout
);
    logic [DATA_WIDTH-1:0] largest, second_largest;
    always @(posedge clk) begin
        if(~resetn) begin
            largest <= '0;
            second_largest <= '0;
        end else if ((din > largest && din > second_largest)) begin
            largest <= din;
            second_largest <= largest;
        end else if (din > second_largest) begin
            second_largest <= din;
        end
    end
    assign dout = second_largest;
endmodule


