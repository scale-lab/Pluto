// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input resetn,
  output logic div2,
  output logic div4,
  output logic div6
);

  logic [1:0] div2_state;  
  logic [3:0] div4_state; 
  logic [5:0] div6_state;  
  
  assign div2 = div2_state[1];
  assign div4 = div4_state[1] | div4_state[2];
  assign div6 = div6_state[1] | div6_state[2] | div6_state[3];
  
  always_ff @(posedge clk) begin
    if (!resetn) begin
      div2_state <= 2'b01;
      div4_state <= 4'b0001;
      div6_state <= 6'b000001;
    end else begin
      div2_state <= {div2_state[0], div2_state[1]};
      
      div4_state <= {div4_state[2:0], div4_state[3]};
      
      div6_state <= {div6_state[4:0], div6_state[5]};
    end
  end

endmodule