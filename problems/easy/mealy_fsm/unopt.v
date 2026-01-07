// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input logic clk,
    input logic resetn,
    input logic din,
    input logic cen,
    output logic doutx,
    output logic douty 
);

    typedef enum logic [2:0] {
        S0, S1, S2, S3, S4
    } state;

    state curr_state;
    state next_state;

    logic din_ff, cen_ff;

    always_ff @(posedge clk) begin
        if (!resetn) begin
            curr_state <= S0;
            din_ff <= 0;
            cen_ff <= 0;
        end else begin
            curr_state <= next_state;
            din_ff <= din;
            cen_ff <= cen;
        end
    end

    always_comb begin : caseblk
        case (curr_state)
            S0: if (din_ff) next_state = S3;
                else        next_state = S1;
            S1: if (din_ff) next_state = S3;
                else        next_state = S2;
            S2: if (din_ff) next_state = S3;
                else        next_state = S2;
            S3: if (din_ff) next_state = S4;
                else        next_state = S1;
            S4: if (din_ff) next_state = S4;
                else        next_state = S1;
            default:        next_state = S0;
        endcase
    end

    assign doutx = cen_ff ? ((curr_state == S1 | curr_state == S2) & ~din_ff) | ((curr_state == S3 | curr_state == S4) & din_ff) : 0;
    assign douty = cen_ff ? (curr_state == S2 & ~din_ff) | (curr_state == S4 & din_ff) : 0;

endmodule