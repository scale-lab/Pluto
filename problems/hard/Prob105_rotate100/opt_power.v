// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input         clk,
  input         load,
  input  [1:0]  ena,
  input  [99:0] data,
  output reg [99:0] q
);
  wire [99:0] rotr = {q[0],   q[99:1]};  
  wire [99:0] rotl = {q[98:0], q[99]};   

  wire is_shift = ena[1] ^ ena[0];      

  wire [99:0] shift_src = ena[0] ? rotr : rotl;

  wire [99:0] q_d = load ? data
                         : (is_shift ? shift_src : q);

  always @(posedge clk) begin
    q <= q_d;
  end
endmodule
