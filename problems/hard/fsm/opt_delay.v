// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model(
    input clk, rst,
    input start,
    input [15:0] data_in,
    output reg [31:0] result,
    output reg done
);
    localparam IDLE = 3'b000;
    localparam CALC1 = 3'b001;
    localparam CALC2 = 3'b010;
    localparam CALC3 = 3'b011;
    localparam DONE = 3'b100;
    
    reg [2:0] state, next_state;
    
    wire [31:0] mult_result1, mult_result2, mult_result3;
    
    assign mult_result1 = data_in * 16'h0005;
    
    assign mult_result2 = data_in * 16'h000A;
    
    assign mult_result3 = data_in * 16'h000F;
    
    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            result <= 0;
            done <= 0;
        end else begin
            state <= next_state;
            done <= 0;
            
            case (state)
                CALC1: result <= mult_result1;
                CALC2: result <= result + mult_result2;
                CALC3: result <= result + mult_result3;
                DONE: done <= 1;
            endcase
        end
    end
    
    always @(*) begin
        next_state = state;
        case (state)
            IDLE: if (start) next_state = CALC1;
            CALC1: next_state = CALC2;
            CALC2: next_state = CALC3;
            CALC3: next_state = DONE;
            DONE: next_state = IDLE;
        endcase
    end
endmodule