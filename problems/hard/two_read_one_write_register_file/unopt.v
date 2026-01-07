// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model #(parameter 
    DATA_WIDTH = 32
) (
    input [DATA_WIDTH-1:0] din,
    input [4:0] wad1,
    input [4:0] rad1, rad2,
    input wen1, ren1, ren2,
    input clk,
    input resetn,
    output logic [DATA_WIDTH-1:0] dout1, dout2,
    output logic collision
);

    reg [DATA_WIDTH-1:0] mem [31:0];
    reg [31:0] valid;

    always_ff @(posedge clk) begin
        if (!resetn) begin
            dout1 <= '0;
            dout2 <= '0;
            collision <= '0;
            valid <= 0; 
        end else begin
            if (wen1) begin
                mem[wad1] <= din;
                valid[wad1] <= 1'b1;
            end

            dout1 <= (ren1 && wen1 && wad1 == rad1) ? din :
                     (ren1 && valid[rad1] ? mem[rad1] : '0);

            dout2 <= (ren2 && wen1 && wad1 == rad2) ? din :
                     (ren2 && valid[rad2] ? mem[rad2] : '0);

            collision <= ((wen1 && ren1 && wad1 == rad1) || 
                          (wen1 && ren2 && wad1 == rad2) || 
                          (ren1 && ren2 && rad1 == rad2));
        end
    end

endmodule
