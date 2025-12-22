// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input  wire        clk,
  input  wire        load,
  input  wire        ena,
  input  wire [1:0]  amount,
  input  wire [63:0] data,
  output reg  [63:0] q
);

  wire use_source = ena;

  wire [63:0] qi = use_source ? q : 64'b0;

  wire [63:0] shift_result =
    amount[1] ? (amount[0] ? {{8{qi[63]}}, qi[63:8]}   
                          : {qi[63], qi[63:1]})     
              : (amount[0] ? {qi[55:0], 8'b0}     
                          : {qi[62:0], 1'b0});  

  always @(posedge clk) begin
    if (load)
      q <= data;                 
    else if (ena)
      q <= shift_result;         
  end
endmodule
