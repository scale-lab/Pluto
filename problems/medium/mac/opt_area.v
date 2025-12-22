// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter W = 16
)(
    input              clk,
    input              rst,
    input              start,
    input      [W-1:0] A1, A2, A3, A4,
    input      [W-1:0] B1, B2, B3, B4,
    output reg [2*W+1:0] Z,
    output reg         done
);
    localparam IDLE=2'd0, RUN=2'd1, OUT=2'd2;
    reg [1:0] state;

    reg  [1:0] idx;

    reg [W-1:0] a_sel, b_sel;
    always @* begin
        case (idx)
            2'd0: begin a_sel = A1; b_sel = B1; end
            2'd1: begin a_sel = A2; b_sel = B2; end
            2'd2: begin a_sel = A3; b_sel = B3; end
            default: begin a_sel = A4; b_sel = B4; end
        endcase
    end

    wire [2*W-1:0] prod = a_sel * b_sel;

    reg [2*W+1:0] acc;
    wire [2*W+1:0] prod_ext = {{2{1'b0}}, prod};

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            idx   <= 2'd0;
            acc   <= '0;
            Z     <= '0;
            done  <= 1'b0;
        end else begin
            done <= 1'b0;

            case (state)
                IDLE: begin
                    if (start) begin
                        acc   <= '0;  
                        idx   <= 2'd0;
                        state <= RUN;
                    end
                end

                RUN: begin
                    acc <= acc + prod_ext; 
                    if (idx == 2'd3) begin
                        state <= OUT;
                    end else begin
                        idx <= idx + 2'd1;
                    end
                end

                OUT: begin
                    Z    <= acc; 
                    done <= 1'b1; 
                    state <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule