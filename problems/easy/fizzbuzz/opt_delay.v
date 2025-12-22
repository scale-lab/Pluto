// Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
// All rights reserved.
//
// This source code is licensed under the BSD-style license found in the
// LICENSE file in the root directory of this source tree.
module opt_model #(
    parameter int FIZZ = 3,
    parameter int BUZZ = 5,
    parameter int MAX_CYCLES = 100
) (
    input  logic clk,
    input  logic resetn,
    output logic fizz,
    output logic buzz,
    output logic fizzbuzz
);

    localparam int MAXW = (MAX_CYCLES <= 1) ? 1 : $clog2(MAX_CYCLES);
    
    logic [MAXW-1:0] cycle_cnt;
    logic [FIZZ-1:0] fizz_oh;
    logic [BUZZ-1:0] buzz_oh;
    
    logic fizz_temp, buzz_temp;
    
    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            cycle_cnt <= '0;
            fizz_oh <= FIZZ'(1);
            buzz_oh <= BUZZ'(1);
        end else begin
            if (cycle_cnt == MAXW'(MAX_CYCLES-1)) begin
                cycle_cnt <= '0;
                fizz_oh <= FIZZ'(1);
                buzz_oh <= BUZZ'(1);
            end else begin
                cycle_cnt <= cycle_cnt + 1'b1;
                fizz_oh <= {fizz_oh[FIZZ-2:0], fizz_oh[FIZZ-1]};
                buzz_oh <= {buzz_oh[BUZZ-2:0], buzz_oh[BUZZ-1]};
            end
        end
    end
    
    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            fizz <= 1'b1;
            buzz <= 1'b1;
            fizzbuzz <= 1'b1;
        end else begin
            fizz <= fizz_oh[0];
            buzz <= buzz_oh[0];
            fizzbuzz <= fizz_oh[0] & buzz_oh[0];
        end
    end

endmodule