// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input resetn,
  output logic div2,
  output logic div4,
  output logic div6
);

  logic cnt2;
  logic [1:0] cnt4;
  logic [2:0] cnt6;  

  always_ff @(posedge clk) begin
    if (!resetn) begin
      cnt2 <= 1'b0;
      cnt4 <= 2'b0;
      cnt6 <= 3'b0;
    end else begin
      cnt2 <= cnt2 + 1'b1;
      cnt4 <= cnt4 + 2'b1;
      if (cnt6 == 3'd5)
        cnt6 <= 3'b0;
      else
        cnt6 <= cnt6 + 3'b1;
    end
  end

  assign div2 = (cnt2 == 1'b1);
  assign div4 = (cnt4 == 2'd1) || (cnt4 == 2'd2);
  assign div6 = (cnt6 == 3'd1) || (cnt6 == 3'd2) || (cnt6 == 3'd3);

endmodule