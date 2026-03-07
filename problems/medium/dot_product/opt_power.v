// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model (
    input  logic [7:0]  din,
    input  logic        clk,
    input  logic        resetn,
    output logic [17:0] dout,
    output logic        run
);

    logic [2:0]  cnt;
    logic [23:0] a_reg;
    logic [17:0] acc;

    always_ff @(posedge clk) begin
        if (!resetn) begin
            cnt   <= 3'd0;
            dout  <= 18'd0;
            acc   <= 18'd0;
            a_reg <= 24'd0;
            run   <= 1'b1;
        end else begin
            run <= 1'b0;

            case (cnt)
                3'd0: begin
                    cnt   <= 3'd1;
                    a_reg <= {a_reg[15:0], din};
                    acc   <= 18'd0;
                end

                3'd1: begin
                    cnt   <= 3'd2;
                    a_reg <= {a_reg[15:0], din};
                end

                3'd2: begin
                    cnt   <= 3'd3;
                    a_reg <= {a_reg[15:0], din};
                end

                3'd3: begin
                    cnt   <= 3'd4;
                    acc   <= a_reg[23:16] * din;
                    a_reg <= {a_reg[15:0], 8'b0};
                end

                3'd4: begin
                    cnt   <= 3'd5;
                    acc   <= acc + a_reg[23:16] * din;
                    a_reg <= {a_reg[15:0], 8'b0};
                end

                default: begin 
                    cnt  <= 3'd0;
                    dout <= acc + a_reg[23:16] * din;
                    run  <= 1'b1;
                end
            endcase
        end
    end

endmodule