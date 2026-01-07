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
  input  [DATA_WIDTH-1:0] din,
  output logic onehot
);

  int i;
  logic [DATA_WIDTH-1:0] num_ones;

  always @(*) begin
      num_ones = 0;
      for (i=0; i < DATA_WIDTH; i++) begin
          num_ones += din[i];
      end
  end

  assign onehot = (num_ones == 1);

endmodule