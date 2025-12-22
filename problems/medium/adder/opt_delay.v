// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter DATA_WIDTH = 32  
) (
    input [DATA_WIDTH-1:0] a,      
    input [DATA_WIDTH-1:0] b,      
    output [DATA_WIDTH-1:0] sum,   
    output cout                    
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
    
    wire [DATA_WIDTH-1:0] p[0:7];
    wire [DATA_WIDTH-1:0] g[0:7];
    
    assign p[0] = p_init;
    assign g[0] = g_init;
    
    function integer clog2;
        input integer value;
        begin
            value = value - 1;
            for (clog2 = 0; value > 0; clog2 = clog2 + 1)
                value = value >> 1;
        end
    endfunction
    
    localparam NUM_STAGES = clog2(DATA_WIDTH);
    
    genvar j, k;
    generate
        for (j = 0; j < NUM_STAGES; j = j + 1) begin : prefix_stage
            for (k = 0; k < DATA_WIDTH; k = k + 1) begin : prefix_bit
                if (k >= (1 << j)) begin
                    assign p[j+1][k] = p[j][k] & p[j][k - (1 << j)];                    
                    assign g[j+1][k] = g[j][k] | (p[j][k] & g[j][k - (1 << j)]);
                end
                else begin
                    assign p[j+1][k] = p[j][k];
                    assign g[j+1][k] = g[j][k];
                end
            end
        end
    endgenerate
    
    wire [DATA_WIDTH:0] c;
    assign c[0] = 1'b0; 
    
    generate
        for (i = 1; i <= DATA_WIDTH; i = i + 1) begin : final_carry
            assign c[i] = g[NUM_STAGES][i-1];
        end
    endgenerate
    
    generate
        for (i = 0; i < DATA_WIDTH; i = i + 1) begin : sum_compute
            assign sum[i] = p_init[i] ^ c[i]; 
        end
    endgenerate
    
    assign cout = c[DATA_WIDTH];
    
endmodule


