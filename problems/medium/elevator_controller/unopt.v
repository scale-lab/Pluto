// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input clk, reset,
    input up_request, down_request,
    output [1:0] state
);

    parameter [2:0] IDLE = 3'b001;       
    parameter [2:0] MOVING_UP = 3'b010;    
    parameter [2:0] MOVING_DOWN = 3'b100;  
    
    reg [2:0] internal_state;
    
    assign state = (internal_state == IDLE) ? 2'b00 :
                   (internal_state == MOVING_UP) ? 2'b01 : 2'b10;
    
    wire goto_idle = (internal_state == MOVING_UP && !up_request) || 
                     (internal_state == MOVING_DOWN && !down_request);
                     
    wire goto_up = (internal_state == IDLE && up_request) || 
                   (internal_state == MOVING_UP && up_request);
                   
    wire goto_down = (internal_state == IDLE && !up_request && down_request) || 
                     (internal_state == MOVING_DOWN && down_request);
    
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            internal_state <= IDLE;
        end
        else begin
            if (goto_idle)
                internal_state <= IDLE;
            else if (goto_up)
                internal_state <= MOVING_UP;
            else if (goto_down)
                internal_state <= MOVING_DOWN;
        end
    end

endmodule