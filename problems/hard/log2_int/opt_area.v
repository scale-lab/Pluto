// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  logic signed [15:0] in_0,
  output logic signed [ 7:0] out
);

always @(*) begin
  out = 8'sd0;

  if (!in_0[15]) begin
    if      (in_0[14]) out = 8'sd14;
    else if (in_0[13]) out = 8'sd13;
    else if (in_0[12]) out = 8'sd12;
    else if (in_0[11]) out = 8'sd11;
    else if (in_0[10]) out = 8'sd10;
    else if (in_0[9])  out = 8'sd9;
    else if (in_0[8])  out = 8'sd8;
    else if (in_0[7])  out = 8'sd7;
    else if (in_0[6])  out = 8'sd6;
    else if (in_0[5])  out = 8'sd5;
    else if (in_0[4])  out = 8'sd4;
    else if (in_0[3])  out = 8'sd3;
    else if (in_0[2])  out = 8'sd2;
    else if (in_0[1])  out = 8'sd1;
    else if (in_0[0])  out = 8'sd0;
  end
end

endmodule