// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  logic [7:0]   din,
    output logic [255:0] dout
);
  localparam int unsigned OUT_WIDTH = 256;
  always @(*) begin : decode_comb
    dout = {OUT_WIDTH{1'b1}} >> (OUT_WIDTH - din - 1);
  end
endmodule

