// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input wire clk,
    input wire resetn,
    input wire din,
    input wire cen,
    output reg doutx,
    output reg douty 
);
    parameter [2:0] S0 = 3'b000;  
    parameter [2:0] S1 = 3'b001; 
    parameter [2:0] S2 = 3'b010; 
    parameter [2:0] S3 = 3'b011; 
    parameter [2:0] S4 = 3'b100; 
    
    reg [2:0] curr_state, next_state;
    reg din_ff, cen_ff;

    always @(posedge clk) begin
        if (!resetn) begin
            curr_state <= S0;
            din_ff <= 1'b0;
            cen_ff <= 1'b0;
        end else begin
            curr_state <= next_state;
            din_ff <= din;
            cen_ff <= cen;
        end
    end

    always @(*) begin
        case (curr_state)
            S0: begin
                if (din_ff) next_state = S3;
                else next_state = S1;
            end
            S1: begin
                if (din_ff) next_state = S3;
                else next_state = S2;
            end
            S2: begin
                if (din_ff) next_state = S3;
                else next_state = S2;
            end
            S3: begin
                if (din_ff) next_state = S4;
                else next_state = S1;
            end
            S4: begin
                if (din_ff) next_state = S4;
                else next_state = S1;
            end
            default: next_state = S0;
        endcase
    end

    always @(*) begin
        if (cen_ff) begin
            if ((curr_state == S1 || curr_state == S2) && !din_ff) 
                doutx = 1'b1;
            else if ((curr_state == S3 || curr_state == S4) && din_ff)
                doutx = 1'b1;
            else
                doutx = 1'b0;
                
            if ((curr_state == S2 && !din_ff) || (curr_state == S4 && din_ff))
                douty = 1'b1;
            else
                douty = 1'b0;
        end else begin
            doutx = 1'b0;
            douty = 1'b0;
        end
    end

endmodule