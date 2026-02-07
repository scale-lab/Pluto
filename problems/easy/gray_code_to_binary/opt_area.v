// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter
  DATA_WIDTH = 16
) (
  input [DATA_WIDTH-1:0] gray,
  output [DATA_WIDTH-1:0] bin
);

  assign bin[DATA_WIDTH-1] = gray[DATA_WIDTH-1];
  assign bin[DATA_WIDTH-2] = gray[DATA_WIDTH-2] ^ gray[DATA_WIDTH-1];
  
  genvar i;
  generate
    for (i = DATA_WIDTH-3; i >= 0; i = i - 1) begin : gen_bin
      assign bin[i] = gray[i] ^ bin[i+1];
    end
  endgenerate

endmodule
