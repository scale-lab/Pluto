// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model #(
    parameter BITWIDTH = 3
)(
    input [BITWIDTH-1:0] din,
    input sortit,
    input clk,
    input resetn,
    output logic [8*BITWIDTH:0] dout
);

    localparam NINPUTS = 8;

    logic [BITWIDTH-1:0] mem [NINPUTS-1:0];
    logic [2:0] addr;
    logic [BITWIDTH-1:0] tmp;

    logic [8*BITWIDTH:0] dout_next;
    logic [BITWIDTH-1:0] s_data [NINPUTS-1:0];
    logic [(NINPUTS*BITWIDTH)-1:0] sorted_vector;

    always@(*) begin
        logic [BITWIDTH-1:0] s_data [NINPUTS-1:0];
        logic [(NINPUTS*BITWIDTH)-1:0] sorted_vector;

        dout_next = '0;

        if (sortit) begin
            for (int i = 0; i < NINPUTS; i++) begin
                s_data[i] = mem[i];
            end

            for (int pass = 0; pass < NINPUTS; pass++) begin
                for (int i = 0; i < NINPUTS - 1; i++) begin
                    if (s_data[i] < s_data[i+1]) begin
                        {s_data[i], s_data[i+1]} = {s_data[i+1], s_data[i]};
                    end
                end
            end

            sorted_vector = {s_data[7], s_data[6], s_data[5], s_data[4],
                             s_data[3], s_data[2], s_data[1], s_data[0]};
            
            dout_next = {1'b0, sorted_vector};
            
            for (int i = 0; i < NINPUTS; i++) begin
                mem[i] = s_data[i];
            end

        end
    end

    always_ff @(posedge clk) begin
        if (!resetn) begin
            addr <= '0;
            dout <= '0;
            for (int i = 0; i < NINPUTS; i++) begin
                mem[i] <= '0;
            end
        end else begin
            dout <= dout_next;

            if (!sortit) begin
                mem[addr] <= din;
                addr <= addr + 1;
            end
        end
    end
endmodule