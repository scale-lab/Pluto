// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter DATA_WIDTH = 32
)(
    input  wire clk,
    input  wire resetn,
    input  wire [DATA_WIDTH-1:0] din,
    input  wire [4:0] wad1,
    input  wire [4:0] rad1,
    input  wire [4:0] rad2,
    input  wire wen1,
    input  wire ren1,
    input  wire ren2,
    output reg [DATA_WIDTH-1:0] dout1,
    output reg [DATA_WIDTH-1:0] dout2,
    output reg collision
);

    reg [DATA_WIDTH-1:0] mem [0:31];
    reg [31:0] valid;
    
    function addr_eq;
        input [4:0] a, b;
        addr_eq = (a == b);
    endfunction
    
    wire coll_r1r2 = ren1 & ren2 & addr_eq(rad1, rad2);
    wire coll_wr1 = wen1 & ren1 & addr_eq(wad1, rad1);  
    wire coll_wr2 = wen1 & ren2 & addr_eq(wad1, rad2);
    
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            dout1 <= '0;
            dout2 <= '0;
            collision <= 1'b0;
            valid <= '0;
        end else begin
            if (wen1) begin
                mem[wad1] <= din;
                valid[wad1] <= 1'b1;
            end
            
            dout1 <= coll_wr1 ? din : 
                     (ren1 & valid[rad1]) ? mem[rad1] : '0;
                     
            dout2 <= coll_wr2 ? din :
                     (ren2 & valid[rad2]) ? mem[rad2] : '0;
            
            collision <= coll_r1r2 | coll_wr1 | coll_wr2;
        end
    end

endmodule