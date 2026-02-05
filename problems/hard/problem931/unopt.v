// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.

module unopt_model (
    input        CLK,
    input        RST_N,
    input        LOAD,
    input  [2:0] LOAD_VAL,
    input        UP_DOWN,
    input        CARRY_IN,
    output reg [2:0] Q
);
    reg [2:0] q_core;      
    reg [2:0] q_delay1; 

    wire [2:0] delta = 3'b001 + {2'b00, CARRY_IN};
    wire [2:0] q_next = LOAD ? LOAD_VAL :
                        (UP_DOWN ? (q_core + delta) : (q_core - delta));

    always @(posedge CLK or negedge RST_N) begin
        if (!RST_N) begin
            q_core   <= 3'b000;
            q_delay1 <= 3'b000;
            Q        <= 3'b000;
        end else begin
            q_core   <= q_next;

            q_delay1 <= q_next;   
            Q        <= q_delay1;

        end
    end
endmodule

