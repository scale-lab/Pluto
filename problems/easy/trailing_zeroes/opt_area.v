// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter
  DATA_WIDTH = 32
) (
  input  [DATA_WIDTH-1:0] din,
  output logic [$clog2(DATA_WIDTH):0] dout
);

logic [6:0] temp_out [32:0];

assign temp_out[32] = 7'd32;

genvar i;
generate
    for (i = 31; i >= 0; i--) begin : gen_priority
        assign temp_out[i] = din[i] ? i[6:0] : temp_out[i+1];
    end
endgenerate

assign dout = temp_out[0];

endmodule