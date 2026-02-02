// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input  clk,
    input  resetn,
    input  din,
    output logic dout
);

    parameter S0    = 3'd0,  
              S1    = 3'd1,   
              S10   = 3'd2,   
              S101  = 3'd3,   
              S1010 = 3'd4; 

    logic [2:0] state, next_state;

    always @(posedge clk) begin
        if (!resetn)
            state <= S0;
        else
            state <= next_state;
    end

    always @(*) begin
        case (state)
            S0:     next_state = din ? S1    : S0;
            S1:     next_state = din ? S1    : S10;
            S10:    next_state = din ? S101  : S0;
            S101:   next_state = din ? S1    : S1010;  
            S1010:  next_state = din ? S101    : S0;     
            default:next_state = S0;
        endcase
    end

    always @(*) begin
        dout = (state == S1010);
    end

endmodule
