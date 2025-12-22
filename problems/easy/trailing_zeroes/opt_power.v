// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter int DATA_WIDTH = 32
) (
  input  logic [DATA_WIDTH-1:0]        din,
  output logic [$clog2(DATA_WIDTH):0]  dout   
);
  localparam int WN = (DATA_WIDTH > 1) ? $clog2(DATA_WIDTH) : 1;
  localparam int W  = WN + 1;                                   

  logic [WN-1:0] idx;
  logic          found;

  always_comb begin
    idx   = '0;
    found = 1'b0;

    for (int unsigned i = 0; i < DATA_WIDTH; i++) begin
      if (!found && din[i]) begin
        idx   = WN'(i);  
        found = 1'b1;
      end
    end
  end

  assign dout = found ? {1'b0, idx} : W'(DATA_WIDTH);

endmodule
