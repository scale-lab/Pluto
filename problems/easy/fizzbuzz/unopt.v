// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This problem is derived from ChipDev (https://chipdev.io/)
// Original code copyright remains with ChipDev authors
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module unopt_model #(parameter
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

    always_ff @(posedge clk) begin
        if (!resetn) begin
            counter <= 0;
        end else begin
            if (counter == MAX_CYCLES - 1)
                counter <= 0;
            else
                counter <= counter + 1;
        end
    end

    always_comb begin
        fizz = (counter % FIZZ == 0);
        buzz = (counter % BUZZ == 0);
        fizzbuzz = (fizz && buzz);
    end

endmodule