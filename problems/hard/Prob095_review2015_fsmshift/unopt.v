// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// Portions of this code are derived from:
// - VerilogEval (https://github.com/NVlabs/verilog-eval)
//   Copyright (c) 2023-2024 NVIDIA Research Projects, licensed under MIT License
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
  input  clk,
  input  reset,
  output reg shift_ena
);
  parameter B0=0, B1=1, B2=2, B3=3, Done=4;

  reg [2:0] state, next;

  always @* begin
    case (state)
      B0:   next = B1;
      B1:   next = B2;
      B2:   next = B3;
      B3:   next = Done;
      Done: next = Done;
      default: next = B0;
    endcase
  end

  always @(posedge clk) begin
    if (reset) begin
      state     <= B0;
      shift_ena <= 1'b1;          
    end else begin
      state     <= next;
      shift_ena <= (next != Done); 
    end
  end
endmodule
