// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter W = 8
)(
    input  wire                     clk,
    input  wire                     rstn,
    input  wire                     in_valid,
    input  wire signed [W*9-1:0]    image,
    input  wire signed [W*4-1:0]    kernel,
    output reg                      out_valid,
    output reg  signed [16*4-1:0]   result
);

    reg [2:0] state;
    reg [1:0] out_idx;  
    
    reg signed [W-1:0] mux_img [0:3];  
    reg signed [W-1:0] mux_ker [0:3];  
    wire signed [15:0] prod [0:3];  
    wire signed [17:0] sum;            
    
    reg signed [W-1:0] img_r [0:8];
    reg signed [W-1:0] ker_r [0:3];
    
    integer i;
    always @(posedge clk) begin
        if (in_valid) begin
            for (i = 0; i < 9; i = i + 1)
                img_r[i] <= image[W*i +: W];
            for (i = 0; i < 4; i = i + 1)
                ker_r[i] <= kernel[W*i +: W];
        end
    end
    
    always @(*) begin
        case (out_idx)
            2'b00: begin  
                mux_img[0] = img_r[0]; mux_ker[0] = ker_r[0];
                mux_img[1] = img_r[1]; mux_ker[1] = ker_r[1];
                mux_img[2] = img_r[3]; mux_ker[2] = ker_r[2];
                mux_img[3] = img_r[4]; mux_ker[3] = ker_r[3];
            end
            2'b01: begin 
                mux_img[0] = img_r[1]; mux_ker[0] = ker_r[0];
                mux_img[1] = img_r[2]; mux_ker[1] = ker_r[1];
                mux_img[2] = img_r[4]; mux_ker[2] = ker_r[2];
                mux_img[3] = img_r[5]; mux_ker[3] = ker_r[3];
            end
            2'b10: begin 
                mux_img[0] = img_r[3]; mux_ker[0] = ker_r[0];
                mux_img[1] = img_r[4]; mux_ker[1] = ker_r[1];
                mux_img[2] = img_r[6]; mux_ker[2] = ker_r[2];
                mux_img[3] = img_r[7]; mux_ker[3] = ker_r[3];
            end
            2'b11: begin 
                mux_img[0] = img_r[4]; mux_ker[0] = ker_r[0];
                mux_img[1] = img_r[5]; mux_ker[1] = ker_r[1];
                mux_img[2] = img_r[7]; mux_ker[2] = ker_r[2];
                mux_img[3] = img_r[8]; mux_ker[3] = ker_r[3];
            end
        endcase
    end
    
    assign prod[0] = $signed(mux_img[0]) * $signed(mux_ker[0]);
    assign prod[1] = $signed(mux_img[1]) * $signed(mux_ker[1]);
    assign prod[2] = $signed(mux_img[2]) * $signed(mux_ker[2]);
    assign prod[3] = $signed(mux_img[3]) * $signed(mux_ker[3]);
    
    assign sum = $signed(prod[0]) + $signed(prod[1]) + 
                 $signed(prod[2]) + $signed(prod[3]);
    
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            state <= 3'b000;
            out_idx <= 2'b00;
            out_valid <= 1'b0;
            result <= '0;
        end else begin
            case (state)
                3'b000: begin 
                    if (in_valid) begin
                        state <= 3'b001;
                        out_idx <= 2'b00;
                        out_valid <= 1'b0;
                    end
                end
                
                3'b001: begin 
                    result[16*0 +: 16] <= sum[15:0];
                    out_idx <= 2'b01;
                    state <= 3'b010;
                end
                
                3'b010: begin  
                    result[16*1 +: 16] <= sum[15:0];
                    out_idx <= 2'b10;
                    state <= 3'b011;
                end
                
                3'b011: begin  
                    result[16*2 +: 16] <= sum[15:0];
                    out_idx <= 2'b11;
                    state <= 3'b100;
                end
                
                3'b100: begin  
                    result[16*3 +: 16] <= sum[15:0];
                    out_valid <= 1'b1;
                    state <= 3'b000;
                end
            endcase
        end
    end
endmodule