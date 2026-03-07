// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter DATA_WIDTH = 32
) (
  input logic [DATA_WIDTH-1:0] din,
  output logic [$clog2(DATA_WIDTH):0] dout
);

  logic [DATA_WIDTH-1:0] lsb_mask;

  assign lsb_mask = din & (-din);

  always_comb begin
      dout = DATA_WIDTH;
      for (int i = 0; i < DATA_WIDTH; i++)
        dout = lsb_mask[i] ? i : dout;
  end

endmodule