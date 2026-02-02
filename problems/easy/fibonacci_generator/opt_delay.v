// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter int DATA_WIDTH = 32
) (
    input  wire                   clk,
    input  wire                   resetn,  
    output logic [DATA_WIDTH-1:0] out,
    output logic                  valid
);
    logic [DATA_WIDTH-1:0] a;

    wire [DATA_WIDTH-1:0] next;
    ppa_add_ks #(.W(DATA_WIDTH)) fast_add (.x(a), .y(out), .s(next));

    always_ff @(posedge clk) begin
        if (!resetn) begin
            a   <= 'd0;    
            out <= 'd1;   
            valid <= 1'b0;
        end else begin
            a   <= out;   
            out <= next;  
            valid <= 1'b1;
        end
    end
endmodule


module ppa_add_ks #(parameter int W = 32) (
    input  logic [W-1:0] x,
    input  logic [W-1:0] y,
    output logic [W-1:0] s
);
    logic [W-1:0] g0, p0;
    assign g0 = x & y;
    assign p0 = x ^ y;

    localparam int L = (W <= 1) ? 1 : $clog2(W);

    logic [W-1:0] g[0:L];
    logic [W-1:0] p[0:L];
    assign g[0] = g0;
    assign p[0] = p0;

    genvar i, j;
    generate
        for (i = 1; i <= L; i++) begin : stage
            localparam int SHIFT = (1 << (i-1));
            for (j = 0; j < W; j++) begin : col
                if (j >= SHIFT) begin
                    assign g[i][j] = g[i-1][j] | (p[i-1][j] & g[i-1][j - SHIFT]);
                    assign p[i][j] = p[i-1][j] & p[i-1][j - SHIFT];
                end else begin
                    assign g[i][j] = g[i-1][j];
                    assign p[i][j] = p[i-1][j];
                end
            end
        end
    endgenerate

    logic [W:0] c;
    assign c[0] = 1'b0;
    generate
        for (j = 0; j < W; j++) begin : carry_sum
            assign c[j+1] = g[L][j];    
            assign s[j]   = p0[j] ^ c[j];
        end
    endgenerate
endmodule