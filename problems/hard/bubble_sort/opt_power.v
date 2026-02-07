// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter 
    BITWIDTH = 3
) (
    input [BITWIDTH-1:0] din,
    input sortit,
    input clk,
    input resetn,
    output logic [8*BITWIDTH:0] dout
);

    localparam NINPUTS = 8;

    logic [BITWIDTH-1:0] mem [NINPUTS-1:0];
    logic [BITWIDTH-1:0] tmp;
    logic [NINPUTS*BITWIDTH-1:0] dout_preff;
    logic [2:0] addr;  

    integer i;

    always_ff @(posedge clk) begin
        if (!resetn) begin
            addr <= 0;
            dout <= 0;
            for (i = 0; i < 8; i = i + 1)
                mem[i] <= {BITWIDTH{1'b0}};
        end else if (!sortit) begin
            mem[addr] <= din;
            addr <= addr + 1;
            dout <= dout_preff;
        end else begin
            dout <= dout_preff; 
        end
    end

    always@(*) begin
        if (sortit) begin
            integer i, j;
            for (i = 0; i < NINPUTS; i = i + 1) begin
                for (j = 0; j < NINPUTS - i - 1; j = j + 1) begin
                    if (mem[j] < mem[j + 1]) begin
                        tmp = mem[j];
                        mem[j] = mem[j + 1];
                        mem[j + 1] = tmp;
                    end
                end
            end
        end
    end

    always@(*) begin
        dout_preff = 0;  
        if (sortit) begin
            integer k;
            for (k = 0; k < NINPUTS; k = k + 1) begin
                dout_preff[BITWIDTH*k+:BITWIDTH] = mem[k];
            end
        end
    end

endmodule

