// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input        CLK,
    input        RST_N,
    input        LOAD,
    input  [2:0] LOAD_VAL,
    input        UP_DOWN,
    input        CARRY_IN,
    output reg [2:0] Q
);

    reg [2:0] next_Q;

    always @(*) begin
        if (LOAD) begin
            next_Q = LOAD_VAL;
        end else if (UP_DOWN) begin
            next_Q = Q + 3'b001 + {2'b00, CARRY_IN};
        end else begin
            next_Q = Q - 3'b001 - {2'b00, CARRY_IN};
        end
    end

    wire ce = (next_Q != Q); 

    always @(posedge CLK or negedge RST_N) begin
        if (!RST_N) begin
            Q <= 3'b000;
        end else if (ce) begin
            Q <= next_Q;
        end
    end

endmodule
