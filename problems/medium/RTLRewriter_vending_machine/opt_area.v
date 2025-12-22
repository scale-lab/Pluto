// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model(
                      clk,
                      reset,
                      condition,
                      sel,
                      discountA,
                      discountB,
                      discountC,
                      discountD,
                      total_discount,
                      sell_signal
                      );
    localparam  S0 = 4'b0000,
               S1 = 4'b0001,
               S2 = 4'b0010,
               S5 = 4'b0011;

    parameter DATA_WIDTH = 64;
    parameter K = 16;

    input wire clk, reset, condition, sel;
    input wire [K*DATA_WIDTH-1:0] discountA, discountB, discountC, discountD;

    output reg sell_signal;
    output reg [K*DATA_WIDTH-1:0] total_discount;

    reg [3:0] next_state;
    reg [3:0] state;  
    reg [K*DATA_WIDTH-1:0] discount1, discount2;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= S0; 
        end else begin
            state <= next_state;
        end
    end

   always @(*) begin
        if (sel) begin
            discount1 = discountA;
            discount2 = discountB;
        end else begin
            discount1 = discountC;
            discount2 = discountD;
        end
        total_discount = discount1 + discount2;
    end

    always @(*) begin
        case (state)
            S0: begin
                next_state = condition ? S2 : S1;
                sell_signal = 1'b1;
            end
            S1: begin
                next_state = condition ? S5 : S0;
                sell_signal = 1'b1;
            end
            S2: begin
                next_state = condition ? S2 : S5;
                sell_signal = 1'b0;
            end
            S5: begin
                next_state = condition ? S0 : S2;
                sell_signal = 1'b0;
            end
            default: begin
                next_state = S0;  
                sell_signal = 1'b0;
            end
        endcase
    end
endmodule