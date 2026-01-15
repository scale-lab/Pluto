// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.

module opt_model #(
    parameter int FIZZ       = 3,
    parameter int BUZZ       = 5,
    parameter int MAX_CYCLES = 100
) (
    input  logic clk,
    input  logic resetn,     
    output logic fizz,
    output logic buzz,
    output logic fizzbuzz
);

    localparam int CW = $clog2(MAX_CYCLES);
    localparam int FW = $clog2(FIZZ);
    localparam int BW = $clog2(BUZZ);

    logic [CW-1:0] counter;

    logic [FW-1:0] fizz_rem;
    logic [BW-1:0] buzz_rem;

    wire wrap = (counter == MAX_CYCLES-1);

    always_ff @(posedge clk) begin
        if (!resetn) begin
            counter  <= '0;
            fizz_rem <= '0;  
            buzz_rem <= '0;
        end else if (wrap) begin
            counter  <= '0;   
            fizz_rem <= '0;   
            buzz_rem <= '0;
        end else begin
            counter <= counter + 1'b1;

            if (fizz_rem == '0) fizz_rem <= FIZZ-1;
            else                fizz_rem <= fizz_rem - 1'b1;

            if (buzz_rem == '0) buzz_rem <= BUZZ-1;
            else                buzz_rem <= buzz_rem - 1'b1;
        end
    end

    assign fizz     = (!resetn) ? 1'b1 : (fizz_rem == '0);
    assign buzz     = (!resetn) ? 1'b1 : (buzz_rem == '0);
    assign fizzbuzz = (!resetn) ? 1'b1 : ((fizz_rem == '0) && (buzz_rem == '0));

endmodule
