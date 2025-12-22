// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input clk, rst,
    input start,
    input [15:0] data_in,
    output reg [31:0] result,
    output reg done
);
    localparam [2:0] IDLE  = 3'b000,
                    CALC1 = 3'b001,
                    CALC2 = 3'b011,
                    CALC3 = 3'b010,
                    DONE  = 3'b110; 
    
    reg [2:0] state, next_state;
    reg [15:0] mult_b;
    wire [31:0] mult_result;
    
    assign mult_result = data_in * mult_b;
    
    always @(posedge clk) begin
        if (rst) begin
            state  <= IDLE;
            result <= 0;
            done   <= 0;
        end else begin
            state <= next_state;
            done  <= 0;
            
            case (state)
                CALC1: result <= mult_result;
                CALC2: result <= result + mult_result;
                CALC3: result <= result + mult_result;
                DONE:  done   <= 1;
            endcase
        end
    end
    
    always @(*) begin
        next_state = state;
        mult_b     = 16'h0000;
        
        case (state)
            IDLE: begin
                if (start) next_state = CALC1;
            end
            CALC1: begin
                mult_b     = 16'h0005;  
                next_state = CALC2;
            end
            CALC2: begin
                mult_b     = 16'h000A; 
                next_state = CALC3;
            end
            CALC3: begin
                mult_b     = 16'h000F;  
                next_state = DONE;
            end
            DONE: begin
                next_state = IDLE;
            end
        endcase
    end
endmodule
