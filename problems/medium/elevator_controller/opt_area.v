// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input clk, reset,
    input up_request, down_request,
    output [1:0] state
);

    parameter IDLE = 2'b00;
    parameter MOVING_UP = 2'b01;
    parameter MOVING_DOWN = 2'b10;
    
    // Single state register
    reg [1:0] current_state;
    
    assign state = current_state;

    always @(posedge clk or posedge reset) begin
        if (reset)
            current_state <= IDLE;
        else begin
            case (current_state)
                IDLE: 
                    if (up_request)
                        current_state <= MOVING_UP;
                    else if (down_request)
                        current_state <= MOVING_DOWN;
                
                MOVING_UP:
                    if (!up_request)
                        current_state <= IDLE;
                
                MOVING_DOWN:
                    if (!down_request)
                        current_state <= IDLE;
                
                default: 
                    current_state <= IDLE;
            endcase
        end
    end
    
endmodule