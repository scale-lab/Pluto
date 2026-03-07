// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
  parameter int DATA_WIDTH = 64,
  parameter int K = 16
) (
  input  logic clk,
  input  logic reset,
  input  logic condition,
  input  logic sel,

  input  logic [K*DATA_WIDTH-1:0] discountA,
  input  logic [K*DATA_WIDTH-1:0] discountB,
  input  logic [K*DATA_WIDTH-1:0] discountC,
  input  logic [K*DATA_WIDTH-1:0] discountD,

  output logic sell_signal,
  output logic [K*DATA_WIDTH-1:0] total_discount
);
    localparam  S0 = 2'b00,
                S1 = 2'b01,
                S2 = 2'b10,
                S5 = 2'b11;

    reg [1:0] next_state;
    reg [1:0] state;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= S0; 
        end else begin
            state <= next_state;
        end
    end

    always @(*) begin
        total_discount = sel ? (discountA + discountB) : (discountC + discountD);
    end

    always @(*) begin
        case (state)
            S0: begin
                next_state = condition ? S2 : S1;
            end
            S1: begin
                next_state = condition ? S5 : S0;
            end
            S2: begin
                next_state = condition ? S2 : S5;
            end
            S5: begin
                next_state = condition ? S0 : S2;
            end
            default: begin
                next_state = S0;
            end
        endcase
    end

    always @(*) begin
        sell_signal = ~state[1];
    end
endmodule