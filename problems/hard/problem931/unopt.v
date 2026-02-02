// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input CLK,
    input LOAD,
    input [2:0] LOAD_VAL,
    input UP_DOWN,
    input CARRY_IN,
    output reg [2:0] Q
);

reg [2:0] Q_reg1, Q_reg2, Q_reg3;

always @(posedge CLK) begin
    Q_reg1 <= Q;
end

always @(posedge CLK) begin
    Q_reg2 <= Q_reg1;
end

always @(posedge CLK) begin
    Q_reg3 <= Q_reg2;
end

always @(posedge CLK) begin
    if (LOAD) begin
        Q <= LOAD_VAL;
    end else begin
        if (UP_DOWN) begin
            Q <= Q_reg1 + CARRY_IN + 3'b001;
        end else begin
            Q <= Q_reg1 - CARRY_IN - 3'b001;
        end
    end
end

endmodule
