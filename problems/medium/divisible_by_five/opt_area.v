// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input resetn,
  input din,
  output logic dout
);
    
    logic [2:0] state;
    
    always_ff @(posedge clk) begin
        if (!resetn)
            state <= 3'd0;  
        else
            case ({state, din})
                4'b0000: state <= 3'd1;  
                4'b0001: state <= 3'd2;  
                4'b0010: state <= 3'd1;  
                4'b0011: state <= 3'd2;  
                4'b0100: state <= 3'd3;  
                4'b0101: state <= 3'd4;  
                4'b0110: state <= 3'd5;  
                4'b0111: state <= 3'd1;  
                4'b1000: state <= 3'd2;  
                4'b1001: state <= 3'd3;  
                4'b1010: state <= 3'd4;  
                4'b1011: state <= 3'd5; 
                default: state <= 3'd0;
            endcase
    end
    assign dout = (state == 3'd1);

endmodule