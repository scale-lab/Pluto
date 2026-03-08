// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(parameter
    FIZZ=3,
    BUZZ=5,
    MAX_CYCLES=100
) (
    input clk,
    input resetn,
    output logic fizz,
    output logic buzz,
    output logic fizzbuzz
);
    logic [$clog2(MAX_CYCLES)-1:0] counter;
    logic [$clog2(FIZZ)-1:0] fizz_cnt;
    logic [$clog2(BUZZ)-1:0] buzz_cnt;

    always @(posedge clk) begin
        if (!resetn) begin
            counter <= 0;
            fizz_cnt <= 0;
            buzz_cnt <= 0;
        end else begin
            counter <= (counter >= MAX_CYCLES) ? 0 : counter + 1;
            fizz_cnt <= (fizz_cnt == FIZZ-1 || counter >= MAX_CYCLES-1) ? 0 : fizz_cnt + 1;
            buzz_cnt <= (buzz_cnt == BUZZ-1 || counter >= MAX_CYCLES-1) ? 0 : buzz_cnt + 1;
        end
    end

    assign fizz = (fizz_cnt == '0);
    assign buzz = (buzz_cnt == '0);
    assign fizzbuzz = (fizz) & (buzz);

endmodule