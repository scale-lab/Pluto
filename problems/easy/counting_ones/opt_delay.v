// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter
  DATA_WIDTH = 16
) (
  input [DATA_WIDTH-1:0] din,
  output logic [$clog2(DATA_WIDTH):0] dout
);
  
  localparam NUM_CHUNKS = (DATA_WIDTH + 3) / 4;
  logic [2:0] chunk_counts[NUM_CHUNKS];
  
  genvar i;
  for (i = 0; i < NUM_CHUNKS; i = i + 1) begin : gen_chunks
    localparam int VALID_BITS = (i == NUM_CHUNKS-1 && DATA_WIDTH % 4 != 0) ? 
                               DATA_WIDTH % 4 : 4;
    
    logic [3:0] chunk;
    assign chunk = (i * 4 < DATA_WIDTH) ? din[i*4 +: (VALID_BITS)] : 4'b0;
    
    always_comb begin
      case (chunk)
        4'b0000: chunk_counts[i] = 3'd0;
        4'b0001, 4'b0010, 4'b0100, 4'b1000: chunk_counts[i] = 3'd1;
        4'b0011, 4'b0101, 4'b0110, 4'b1001, 4'b1010, 4'b1100: chunk_counts[i] = 3'd2;
        4'b0111, 4'b1011, 4'b1101, 4'b1110: chunk_counts[i] = 3'd3;
        4'b1111: chunk_counts[i] = 3'd4;
        default: chunk_counts[i] = 3'd0;
      endcase
    end
  end
  
  
  if (DATA_WIDTH <= 4) begin : small_case
    assign dout = chunk_counts[0];
  end
  else begin : larger_case
    logic [$clog2(DATA_WIDTH):0] final_sum;
    
    always_comb begin
      final_sum = '0;
      for (int j = 0; j < NUM_CHUNKS; j++) begin
        final_sum = final_sum + chunk_counts[j];
      end
    end
    
    assign dout = final_sum;
  end
endmodule