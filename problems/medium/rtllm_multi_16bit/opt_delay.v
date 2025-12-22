// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input         clk,     
    input         rst_n,     
    input         start,      
    input  [15:0] ain,       
    input  [15:0] bin,      
    output reg [31:0] yout,  
    output reg        done   
);

    reg [15:0] a_reg, b_reg;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_reg <= 16'd0;
            b_reg <= 16'd0;
            yout  <= 32'd0;
            done  <= 1'b0;
        end else begin
            done <= 1'b0;  

            if (start) begin
                a_reg <= ain;
                b_reg <= bin;
                yout  <= ain * bin;
                done  <= 1'b1;
            end
        end
    end

endmodule
