// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter
  DATA_WIDTH = 8,
  PIPELINE_STAGES = 2 
) (
  input clk,
  input resetn,
  output logic [DATA_WIDTH-1:0] out
);
  logic [DATA_WIDTH-1:0] bin_count;

  logic [DATA_WIDTH-1:0] shifted_pipe [PIPELINE_STAGES-1:0];
  logic [DATA_WIDTH-1:0] bin_count_pipe [PIPELINE_STAGES-1:0];
  
  always_ff @(posedge clk or negedge resetn) begin
    if (!resetn)
      bin_count <= '0;  
    else
      bin_count <= bin_count + 1'b1;  
  end
  
  always_ff @(posedge clk or negedge resetn) begin
    if (!resetn) begin
      shifted_pipe[0] <= '0;
      bin_count_pipe[0] <= '0;
    end else begin
      shifted_pipe[0] <= (bin_count >> 1);
      bin_count_pipe[0] <= bin_count;
    end
  end
  
  genvar i;
  generate
    for (i = 1; i < PIPELINE_STAGES; i++) begin : pipeline_stages
      always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
          shifted_pipe[i] <= '0;
          bin_count_pipe[i] <= '0;
        end else begin
          shifted_pipe[i] <= shifted_pipe[i-1];
          bin_count_pipe[i] <= bin_count_pipe[i-1];
        end
      end
    end
  endgenerate
  
  assign out = bin_count_pipe[PIPELINE_STAGES-1] ^ shifted_pipe[PIPELINE_STAGES-1];
  
endmodule