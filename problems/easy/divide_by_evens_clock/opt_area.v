// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  logic clk,
  input  logic resetn,
  output logic div2,
  output logic div4,
  output logic div6
);

  logic [1:0] temp;
  logic       z;

  assign z    = ~|temp;
  assign div2 = temp[1] ^ div6;

  always_ff @(posedge clk) begin
    if (!resetn) begin
      temp <= 2'b00;
      div4 <= 1'b0;
      div6 <= 1'b0;
    end else begin
      temp[1] <= temp[0];
      temp[0] <= z;

      div6 <= div6 ^ z;

      div4 <= div4 ^ (temp[1] ~^ div6);
    end
  end

endmodule