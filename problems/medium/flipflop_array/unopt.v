// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input [7:0] din,
    input [2:0] addr,
    input wr,
    input rd,
    input clk,
    input resetn,
    output logic [7:0] dout,
    output logic error
);

    reg [7:0] mem [7:0];
    reg [7:0] dout_int;
    reg error_int;

    always @(posedge clk) begin
        if (!resetn) begin
            mem[0] <= 0;
            mem[1] <= 0;
            mem[2] <= 0;
            mem[3] <= 0;
            mem[4] <= 0;
            mem[5] <= 0;
            mem[6] <= 0;
            mem[7] <= 0;
            dout_int <= 0;
            error_int <= 0;
        end
        else begin
            if (!wr & !rd) begin  
                dout_int <= 0;
                error_int <= 0;
            end
            else if (wr & !rd) begin  
                mem[addr] <= din;
                dout_int <= 0;
                error_int <= 0;
            end
            else if (!wr & rd) begin  
                dout_int <= mem[addr];
                error_int <= 0;
            end
            else begin  
                dout_int <= 0;
                error_int <= 1;
            end
        end
    end

    assign dout = dout_int;
    assign error = error_int;

endmodule