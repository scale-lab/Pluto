// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  [7:0] din,
    output reg [255:0] dout
);
  localparam integer DIN_WIDTH = 8;
  integer i;

  always_comb begin : decode_comb
    dout = {(2**DIN_WIDTH){1'b0}};
    for (i = 0; i < ((2**DIN_WIDTH) - 1); i = i + 1) begin
      if (i > din)
        dout[i] = 1'b0;
      else
        dout[i] = 1'b1;
    end
  end
endmodule
