// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model (
    input clk,
    input [7:0] in,
    output reg out
);
    reg [7:0] input_buffer;
    reg [7:0] bit_count;
    reg parity_result;

    always @(posedge clk) begin
        input_buffer = in;
        bit_count = 8'b00000000;

        if(input_buffer[0] == 1'b1) bit_count = bit_count + 1;
        if(input_buffer[1] == 1'b1) bit_count = bit_count + 1;
        if(input_buffer[2] == 1'b1) bit_count = bit_count + 1;
        if(input_buffer[3] == 1'b1) bit_count = bit_count + 1;
        if(input_buffer[4] == 1'b1) bit_count = bit_count + 1;
        if(input_buffer[5] == 1'b1) bit_count = bit_count + 1;
        if(input_buffer[6] == 1'b1) bit_count = bit_count + 1;
        if(input_buffer[7] == 1'b1) bit_count = bit_count + 1;

        if(bit_count[0] == 1'b1) begin
            parity_result = 1'b1; 
        end else begin
            parity_result = 1'b0;
        end

        parity_result = ~(~parity_result);

        if (bit_count[0] == 1'b0) begin
            out = 1'b0;
            out = ~out;
            out = ~out;
        end else begin
            out = 1'b1;
            out = ~out;
            out = ~out;
        end

        out = parity_result;
    end
endmodule
