// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter
    DATA_WIDTH = 8
) (
    input  wire                   clk,
    input  wire                   resetn,
    input  wire [DATA_WIDTH-1:0] din,
    input  wire                   wr,
    output logic [DATA_WIDTH-1:0] dout,
    output logic                  full,
    output logic                  empty
);

    localparam FIFO_DEPTH = 2;
    logic [DATA_WIDTH-1:0] fifo [0:FIFO_DEPTH-1];
    logic [1:0] wr_count; 

    always_ff @(posedge clk) begin
        if (!resetn) begin
            wr_count <= 0;
            fifo[0] <= '0;
            fifo[1] <= '0;
        end
        else if (wr) begin
            fifo[1] <= fifo[0];
            fifo[0] <= din;

            if (!wr_count[1]) 
                wr_count <= wr_count + 1;
        end
    end

    assign empty = (wr_count == 0);
    assign full  = wr_count[1]; 
    assign dout  = empty ? '0 : fifo[wr_count - 1];

endmodule