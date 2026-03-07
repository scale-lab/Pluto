// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter DATA_WIDTH = 8
) (
  input  logic [DATA_WIDTH-1:0] codeIn,
  output logic                  isThermometer
);

  logic [$clog2(DATA_WIDTH):0] transition_count;
  integer j;

  always_comb begin
      transition_count = '0;

      for (j = 0; j < DATA_WIDTH-1; j = j + 1) begin
          if (codeIn[j] ^ codeIn[j+1]) begin
              transition_count = transition_count + 1'b1;
          end
      end
  end

  assign isThermometer = (transition_count == 1'b1);

endmodule