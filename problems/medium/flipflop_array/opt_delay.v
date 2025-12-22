// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input [7:0] din,
    input [2:0] addr,
    input wr,
    input rd,
    input clk,
    input resetn,
    output logic [7:0] dout,
    output logic error
);
  
    reg [7:0] reg_0, reg_1, reg_2, reg_3, reg_4, reg_5, reg_6, reg_7;
    
    reg valid_0, valid_1, valid_2, valid_3, valid_4, valid_5, valid_6, valid_7;
    
    wire is_error = wr & rd;
    wire is_write = wr & !rd;
    wire is_read = rd & !wr;
    
    wire sel_0 = (addr == 3'd0);
    wire sel_1 = (addr == 3'd1);
    wire sel_2 = (addr == 3'd2);
    wire sel_3 = (addr == 3'd3);
    wire sel_4 = (addr == 3'd4);
    wire sel_5 = (addr == 3'd5);
    wire sel_6 = (addr == 3'd6);
    wire sel_7 = (addr == 3'd7);
    
    wire addr_valid = (sel_0 & valid_0) | 
                      (sel_1 & valid_1) | 
                      (sel_2 & valid_2) | 
                      (sel_3 & valid_3) | 
                      (sel_4 & valid_4) | 
                      (sel_5 & valid_5) | 
                      (sel_6 & valid_6) | 
                      (sel_7 & valid_7);
    wire [7:0] read_data = ({8{sel_0}} & reg_0) | 
                           ({8{sel_1}} & reg_1) | 
                           ({8{sel_2}} & reg_2) | 
                           ({8{sel_3}} & reg_3) | 
                           ({8{sel_4}} & reg_4) | 
                           ({8{sel_5}} & reg_5) | 
                           ({8{sel_6}} & reg_6) | 
                           ({8{sel_7}} & reg_7);
    
    wire output_valid = is_read & addr_valid;
    
    always @(posedge clk) begin
        if (!resetn) begin
            dout <= 8'b0;
            error <= 1'b0;
            
            valid_0 <= 1'b0;
            valid_1 <= 1'b0;
            valid_2 <= 1'b0;
            valid_3 <= 1'b0;
            valid_4 <= 1'b0;
            valid_5 <= 1'b0;
            valid_6 <= 1'b0;
            valid_7 <= 1'b0;
        end else begin
            error <= is_error;
            
            dout <= output_valid ? read_data : 8'b0;
            
            if (is_write) begin
                if (sel_0) begin reg_0 <= din; valid_0 <= 1'b1; end
                if (sel_1) begin reg_1 <= din; valid_1 <= 1'b1; end
                if (sel_2) begin reg_2 <= din; valid_2 <= 1'b1; end
                if (sel_3) begin reg_3 <= din; valid_3 <= 1'b1; end
                if (sel_4) begin reg_4 <= din; valid_4 <= 1'b1; end
                if (sel_5) begin reg_5 <= din; valid_5 <= 1'b1; end
                if (sel_6) begin reg_6 <= din; valid_6 <= 1'b1; end
                if (sel_7) begin reg_7 <= din; valid_7 <= 1'b1; end
            end
        end
    end
endmodule