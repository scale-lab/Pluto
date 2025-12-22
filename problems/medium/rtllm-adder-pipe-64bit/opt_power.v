// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter DATA_WIDTH = 64
)(
    input                   clk,
    input                   rst_n,  
    input                   i_en,  
    input  [DATA_WIDTH-1:0] adda,
    input  [DATA_WIDTH-1:0] addb,
    output [DATA_WIDTH:0]   result,  
    output                  o_en  
);

    wire [31:0] a_lo = adda[31:0];
    wire [31:0] a_hi = adda[63:32];
    wire [31:0] b_lo = addb[31:0];
    wire [31:0] b_hi = addb[63:32];


    reg [1:0] en_pipe;
    assign o_en = en_pipe[1];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            en_pipe <= 2'b00;
        else
            en_pipe <= {en_pipe[0], i_en};
    end

 
    reg        c_lo;         
    reg [31:0] s_lo;       

    reg [31:0] s_lo_d1;     
    reg [31:0] a_hi_d1;  
    reg [31:0] b_hi_d1;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {c_lo, s_lo} <= 33'd0;
            s_lo_d1      <= 32'd0;
            a_hi_d1      <= 32'd0;
            b_hi_d1      <= 32'd0;
        end else begin
            if (i_en) begin
                {c_lo, s_lo} <= a_lo + b_lo; 
                a_hi_d1      <= a_hi;
                b_hi_d1      <= b_hi;
            end
            s_lo_d1 <= s_lo;
        end
    end


    reg        c_hi;        
    reg [31:0] s_hi;     

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {c_hi, s_hi} <= 33'd0;
        end else begin
            if (en_pipe[0]) begin
                {c_hi, s_hi} <= a_hi_d1 + b_hi_d1 + c_lo; 
            end
        end
    end

    assign result = {c_hi, s_hi, s_lo_d1};

endmodule
