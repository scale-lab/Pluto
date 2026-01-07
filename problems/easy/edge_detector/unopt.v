// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
  input clk,
  input resetn,
  input din,
  output dout
);

    parameter S00=0, S01=1, S10=2, S11=3;
    logic [1:0] state;

    always @(posedge clk) begin
        if (!resetn) begin
            state <= S00;
        end else begin
            case (state)
                S00 : state <= (din ? S01 : S00);
                S01 : state <= (din ? S11 : S10);
                S10 : state <= (din ? S01 : S00);
                S11 : state <= (din ? S11 : S10);
            endcase
        end
    end

    assign dout = (state == S01);

endmodule