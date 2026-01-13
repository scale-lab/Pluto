// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  wire [7:0]  din,
    input  wire        clk,
    input  wire        resetn,  
    output reg  [17:0] dout,
    output reg         run
);
    reg [2:0] cnt;
    reg [7:0] a1, a2, a3;
    reg [17:0] acc;

    always @(posedge clk) begin
        if (!resetn) begin
            cnt  <= 3'd0;
            a1   <= 8'd0;
            a2   <= 8'd0;
            a3   <= 8'd0;
            acc  <= 18'd0;
            dout <= 18'd0;
            run  <= 1'b1;          
        end else begin
            run <= 1'b0;           

            if (cnt == 3'd5)
                cnt <= 3'd0;
            else
                cnt <= cnt + 3'd1;

            case (cnt)
                3'd0: begin
                    a1  <= din;
                    acc <= 18'd0;         
                end
                3'd1: a2 <= din;
                3'd2: a3 <= din;

                3'd3: acc <= acc + (a1 * din);   
                3'd4: acc <= acc + (a2 * din);   

                3'd5: begin                     
                    dout <= acc + (a3 * din);
                    run  <= 1'b1;
                end
            endcase
        end
    end
endmodule
