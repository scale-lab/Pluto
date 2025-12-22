// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input [7:0] din,
    input clk,
    input resetn,
    output reg [17:0] dout,
    output reg run
);
    reg [2:0] cnt;
    
    reg [17:0] acc;
    
    reg [7:0] a_val;
    
    always @(posedge clk) begin
        if (!resetn) begin
            cnt <= 0;
            dout <= 0;
            acc <= 0;
            a_val <= 0;
            run <= 1;
        end else begin
            if (cnt == 5)
                cnt <= 0;
            else
                cnt <= cnt + 1;
                
            run <= (cnt == 5);
            
            case (cnt)
                3'd0: begin
                    a_val <= din;
                    acc <= 0;
                end
                3'd3: begin
                    acc <= acc + (a_val * din);
                end
                3'd1: begin
                    a_val <= din;
                end
                3'd4: begin
                    acc <= acc + (a_val * din);
                end
                3'd2: begin
                    a_val <= din;
                end
                3'd5: begin
                    dout <= acc + (a_val * din);
                end
            endcase
        end
    end
endmodule