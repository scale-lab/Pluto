// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
  input clk,
  input resetn,
  input din,
  output logic dout
);

    parameter MODR=0, MOD0=1, MOD1=2, MOD2=3, MOD3=4, MOD4=5, MOD5=6;
    logic [2:0] state, next_state;

    always_comb begin
        if (resetn) begin
            case (state)
                MODR: next_state = (din ? MOD1 : MOD0);
                MOD0: next_state = (din ? MOD1 : MOD0);
                MOD1: next_state = (din ? MOD3 : MOD2);
                MOD2: next_state = (din ? MOD0 : MOD4);
                MOD3: next_state = (din ? MOD2 : MOD1);
                MOD4: next_state = (din ? MOD4 : MOD3);
                default: next_state = MODR;
            endcase
        end else begin
            next_state = MODR;
        end
    end

    always @(posedge clk) begin
        if (!resetn)
            state <= MODR;
        else if (state != next_state) 
            state <= next_state;
    end

    assign dout = (state == MOD0);


endmodule