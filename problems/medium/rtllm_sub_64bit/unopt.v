// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// Portions derived from RTLLM, Copyright (c) 2024 Nora Lu
//
// This file contains code under multiple licenses:
// - BSD-style license (see LICENSE file)
// - MIT License for RTLLM-derived portions (see LICENSE file)
module unopt_model (
  input [63:0] A,
  input [63:0] B,
  output reg [63:0] result,
  output reg overflow
);
  always @(*) begin
    result = A - B;

    if ((A[63] != B[63]) && (result[63] != A[63])) begin
      overflow = 1;
    end else begin
      overflow = 0;
    end
  end

endmodule