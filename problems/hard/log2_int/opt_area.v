// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  logic signed [15:0] in_0,
  output logic signed [ 7:0] out
);

  logic        valid;
  logic [14:0] din_u;

  always_comb begin
    valid = ~in_0[15];
    din_u = in_0[14:0];

    out = 8'sd0;

    if (valid) begin
      if (|din_u[14:8]) begin
        if (|din_u[14:12]) begin
          if (din_u[14])      out = 8'sd14;
          else if (din_u[13]) out = 8'sd13;
          else                out = 8'sd12;
        end else begin
          if (din_u[11])      out = 8'sd11;
          else if (din_u[10]) out = 8'sd10;
          else if (din_u[9])  out = 8'sd9;
          else                out = 8'sd8;
        end
      end else if (|din_u[7:0]) begin
        if (|din_u[7:4]) begin
          if (din_u[7])       out = 8'sd7;
          else if (din_u[6])  out = 8'sd6;
          else if (din_u[5])  out = 8'sd5;
          else                out = 8'sd4;
        end else begin
          if (din_u[3])       out = 8'sd3;
          else if (din_u[2])  out = 8'sd2;
          else if (din_u[1])  out = 8'sd1;
          else if (din_u[0])  out = 8'sd0;
        end
      end
    end
  end

endmodule