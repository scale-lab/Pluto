// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input resetn,
  input din,
  output logic dout
);
  logic [2:0] state;

  always_ff @(posedge clk) begin
    if (!resetn) begin
      state <= 5;  
    end else begin
      case (state)
        5:       state <= din ? 1 : 0;
        0:       state <= din ? 1 : 0;
        1:       state <= din ? 3 : 2;
        2:       state <= din ? 0 : 4;
        3:       state <= din ? 2 : 1;
        4:       state <= din ? 4 : 3;
        default: state <= 5;
      endcase
    end
  end
  
  assign dout = (state == 0);
endmodule