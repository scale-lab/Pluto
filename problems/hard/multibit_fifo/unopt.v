// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model #(parameter
     DATA_WIDTH=8
 ) (
     input clk,
     input resetn,
     input [DATA_WIDTH-1:0] din,
     input wr,
     output logic [DATA_WIDTH-1:0] dout,
     output logic full,
     output logic empty
 );

     localparam FIFO_DEPTH = 2;
 
     logic [DATA_WIDTH-1:0] fifo [FIFO_DEPTH-1:0];
     logic [$clog2(FIFO_DEPTH):0] wr_count;
 
     always_ff @(posedge clk or negedge resetn)
     begin
         if (!resetn)
         begin
             wr_count <= 0;
             fifo[0] <= 0;
             for (int i=0; i < FIFO_DEPTH; i++) begin
                 fifo[i] <= 0;
             end
         end
         else if (wr)
         begin
             fifo[0] <= din;
             for (int i=1; i < FIFO_DEPTH; i++) begin
                 fifo[i] <= fifo[i-1];
             end
             if (wr_count != FIFO_DEPTH)
                 wr_count <= wr_count + 1;
         end
     end
 
     assign empty = (wr_count == 0);
     assign full  = (wr_count == FIFO_DEPTH);
     assign dout  = empty ? '0 : fifo[wr_count-1];
 
 endmodule


 