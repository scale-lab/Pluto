// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  logic signed [15:0] in_0,
  output logic signed [ 7:0] out
);

  logic [15:0] x;
  logic [ 7:0] root;
  logic [10:0] rem;
  logic [10:0] rem_shifted;
  logic [10:0] trial_val;

  always_comb begin
      x           = in_0[15] ? 16'd0 : in_0[15:0];
      root        = 8'd0;
      rem         = 11'd0;
      rem_shifted = 11'd0;
      trial_val   = 11'd0;

      for (int i = 0; i < 8; i++) begin
          rem_shifted = {rem[8:0], x[15:14]};
          x           = {x[13:0], 2'b00};
          root        = {root[6:0], 1'b0};
          trial_val   = {2'b00, root, 1'b1};

          if (rem_shifted >= trial_val) begin
              rem     = rem_shifted - trial_val;
              root[0] = 1'b1;
          end else begin
              rem     = rem_shifted;
          end
      end

      out = root;
  end

endmodule