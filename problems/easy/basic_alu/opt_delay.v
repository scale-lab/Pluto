// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module kogge_stone_adder_cin #(
    parameter integer DATA_WIDTH = 32
)(
    input  wire [DATA_WIDTH-1:0] a,
    input  wire [DATA_WIDTH-1:0] b,
    input  wire                  cin,   
    output wire [DATA_WIDTH-1:0] sum,
    output wire                  cout
);
    wire [DATA_WIDTH-1:0] p_init;  
    wire [DATA_WIDTH-1:0] g_init;  

    genvar i;
    generate
        for (i = 0; i < DATA_WIDTH; i = i + 1) begin : pre_compute
            assign p_init[i] = a[i] ^ b[i];
            assign g_init[i] = a[i] & b[i];
        end
    endgenerate

    function integer clog2;
        input integer value;
        integer v;
        begin
            v = value - 1;
            for (clog2 = 0; v > 0; clog2 = clog2 + 1)
                v = v >> 1;
        end
    endfunction

    localparam integer NUM_STAGES = (DATA_WIDTH <= 1) ? 1 : clog2(DATA_WIDTH);

    wire [NUM_STAGES:0][DATA_WIDTH-1:0] p;
    wire [NUM_STAGES:0][DATA_WIDTH-1:0] g;

    assign p[0] = p_init;
    assign g[0] = g_init;

    genvar j, k;
    generate
        for (j = 0; j < NUM_STAGES; j = j + 1) begin : prefix_stage
            localparam integer SHIFT = (1 << j);
            for (k = 0; k < DATA_WIDTH; k = k + 1) begin : prefix_bit
                if (k >= SHIFT) begin
                    assign p[j+1][k] = p[j][k] & p[j][k - SHIFT];
                    assign g[j+1][k] = g[j][k] | (p[j][k] & g[j][k - SHIFT]);
                end else begin
                    assign p[j+1][k] = p[j][k];
                    assign g[j+1][k] = g[j][k];
                end
            end
        end
    endgenerate

    wire [DATA_WIDTH:0] c;
    assign c[0] = cin;

    generate
        for (i = 0; i < DATA_WIDTH; i = i + 1) begin : sum_compute
            assign c[i+1] = g[NUM_STAGES][i] | (p[NUM_STAGES][i] & cin);
            assign sum[i] = p_init[i] ^ c[i];
        end
    endgenerate

    assign cout = c[DATA_WIDTH];
endmodule

module kogge_stone_adder #(
    parameter integer DATA_WIDTH = 32
)(
    input  wire [DATA_WIDTH-1:0] a,
    input  wire [DATA_WIDTH-1:0] b,
    output wire [DATA_WIDTH-1:0] sum,
    output wire                  cout
);
    wire [DATA_WIDTH-1:0] p_init;  
    wire [DATA_WIDTH-1:0] g_init;  

    genvar i;
    generate
        for (i = 0; i < DATA_WIDTH; i = i + 1) begin : pre_compute
            assign p_init[i] = a[i] ^ b[i];
            assign g_init[i] = a[i] & b[i];
        end
    endgenerate

    function integer clog2;
        input integer value;
        integer v;
        begin
            v = value - 1;
            for (clog2 = 0; v > 0; clog2 = clog2 + 1)
                v = v >> 1;
        end
    endfunction

    localparam integer NUM_STAGES = (DATA_WIDTH <= 1) ? 1 : clog2(DATA_WIDTH);

    wire [NUM_STAGES:0][DATA_WIDTH-1:0] p;
    wire [NUM_STAGES:0][DATA_WIDTH-1:0] g;

    assign p[0] = p_init;
    assign g[0] = g_init;

    genvar j, k;
    generate
        for (j = 0; j < NUM_STAGES; j = j + 1) begin : prefix_stage
            localparam integer SHIFT = (1 << j);
            for (k = 0; k < DATA_WIDTH; k = k + 1) begin : prefix_bit
                if (k >= SHIFT) begin
                    assign p[j+1][k] = p[j][k] & p[j][k - SHIFT];
                    assign g[j+1][k] = g[j][k] | (p[j][k] & g[j][k - SHIFT]);
                end else begin
                    assign p[j+1][k] = p[j][k];
                    assign g[j+1][k] = g[j][k];
                end
            end
        end
    endgenerate

    wire [DATA_WIDTH:0] c;
    assign c[0] = 1'b0;

    generate
        for (i = 0; i < DATA_WIDTH; i = i + 1) begin : sum_compute
            assign c[i+1] = g[NUM_STAGES][i];     // since cin=0
            assign sum[i] = p_init[i] ^ c[i];
        end
    endgenerate

    assign cout = c[DATA_WIDTH];
endmodule


module opt_model #(
    parameter integer DATA_WIDTH = 32
)(
    input  wire [DATA_WIDTH-1:0] a,
    input  wire [DATA_WIDTH-1:0] b,
    output wire [DATA_WIDTH-1:0] a_plus_b,
    output wire [DATA_WIDTH-1:0] a_minus_b,
    output wire [DATA_WIDTH-1:0] not_a,
    output wire [DATA_WIDTH-1:0] a_and_b,
    output wire [DATA_WIDTH-1:0] a_or_b,
    output wire [DATA_WIDTH-1:0] a_xor_b
);
    assign not_a   = ~a;
    assign a_and_b = a & b;
    assign a_or_b  = a | b;
    assign a_xor_b = a ^ b;

    wire cout_add, cout_sub;

    kogge_stone_adder #(.DATA_WIDTH(DATA_WIDTH)) u_add (
        .a   (a),
        .b   (b),
        .sum (a_plus_b),
        .cout(cout_add)
    );

    kogge_stone_adder_cin #(.DATA_WIDTH(DATA_WIDTH)) u_sub (
        .a   (a),
        .b   (~b),
        .cin (1'b1),
        .sum (a_minus_b),
        .cout(cout_sub)
    );
endmodule
