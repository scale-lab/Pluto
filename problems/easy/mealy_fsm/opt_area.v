// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input logic clk,
    input logic resetn,
    input logic din,
    input logic cen,
    output logic doutx,
    output logic douty 
);
    logic [2:0] state;
    logic din_ff, cen_ff;

    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            state <= 3'b000;  
            din_ff <= 1'b0;
            cen_ff <= 1'b0;
        end else begin
            case (state)
                3'b000:  
                    state <= din_ff ? 3'b010 : 3'b001;
                    
                3'b001: 
                    state <= din_ff ? 3'b010 : 3'b101;
                    
                3'b101: 
                    state <= din_ff ? 3'b010 : 3'b101;
                    
                3'b010:  
                    state <= din_ff ? 3'b110 : 3'b001;
                    
                3'b110: 
                    state <= din_ff ? 3'b110 : 3'b001;
                    
                default:
                    state <= 3'b000;
            endcase
            
            din_ff <= din;
            cen_ff <= cen;
        end
    end

    assign doutx = cen_ff & ((~din_ff & ~state[1] & state[0]) | (din_ff & state[1] & ~state[0]));
    assign douty = cen_ff & state[2] & ((~din_ff & ~state[1] & state[0]) | (din_ff & state[1] & ~state[0]));

endmodule


